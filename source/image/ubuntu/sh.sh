#!/usr/bin/env bash
set -euo pipefail

readonly ARG_JOB="${1:-}"
readonly ARG_STEP="${2:-}"
readonly GIT_REPOSITORY_URL="https://github.com/openhundun/artifact"
readonly GIT_REPOSITORY_DIR="$(cd "$(dirname "${0}")/../../.." && pwd)"
readonly SCRIPT_DIR="$(cd "$(dirname "${0}")" && pwd)"
readonly IMAGE_REGISTRY="${IMAGE_REGISTRY:-ghcr.io}"
readonly IMAGE_REPOSITORY_PREFIX="${IMAGE_REPOSITORY_PREFIX:-openhundun}"
readonly IMAGE_ARCH_LIST=("amd64" "arm64")
readonly IMAGE_ARCH="${IMAGE_ARCH:-}"
readonly PACKAGE_API_URL="https://api.github.com/orgs/openhundun/packages/container"
readonly BUILD_ARG_NAME_LIST=(
    "MIRROR_ARG__CERTIFI_WHEEL_URL"
    "MIRROR_ARG__CRATES_IO_INDEX_URL"
    "MIRROR_ARG__LLVM_APT_URL"
    "MIRROR_ARG__LLVM_APT_GPG_URL"
    "MIRROR_ARG__MAVEN_PUBLIC_URL"
    "MIRROR_ARG__PYTHON_DOWNLOAD_URL_AMD64"
    "MIRROR_ARG__PYTHON_DOWNLOAD_URL_ARM64"
    "MIRROR_ARG__SETUPTOOLS_WHEEL_URL"
    "MIRROR_ARG__UBUNTU_APT_URL_AMD64"
    "MIRROR_ARG__UBUNTU_APT_URL_ARM64"
    "MIRROR_ARG__ZIG_URL_AMD64"
    "MIRROR_ARG__ZIG_URL_ARM64"
    "MIRROR_ENV__GOPROXY"
    "MIRROR_ENV__NPM_CONFIG_REGISTRY"
    "MIRROR_ENV__PYPI_INDEX_URL"
    "MIRROR_ENV__PYPI_TRUSTED_HOST"
    "MIRROR_ENV__RUSTUP_DIST_SERVER"
    "MIRROR_ENV__RUSTUP_UPDATE_ROOT"
    "MIRROR_ENV__UV_PYTHON_INSTALL_MIRROR"
    "MIRROR_IMAGE_REGISTRY__DOCKER_IO"
    "MIRROR_IMAGE_REGISTRY__GHCR_IO"
    "MIRROR_IMAGE_REPOSITORY_PREFIX__ASTRAL_SH"
    "MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY"
    "MIRROR_IMAGE_REPOSITORY_PREFIX__OVEN"
    "MIRROR_IMAGE_REPOSITORY_PREFIX__RUST_CROSS"
    "MIRROR_IMAGE_REPOSITORY_PREFIX__RUSTLANG"
)
readonly UBUNTU_IMAGE_LIST=(
    "ubuntu"
    "ubuntu-llvm"
    "ubuntu-go"
    "ubuntu-python"
    "ubuntu-uv"
    "ubuntu-bun"
    "ubuntu-jdk"
    "ubuntu-llvm-zig"
    "ubuntu-jdk-maven"
    "ubuntu-llvm-zig-rust"
    "ubuntu-python-uv"
    "ubuntu-uv-bun"
    "ubuntu-python-uv-bun"
)

function help() {
    echo "USAGE: ${0} <job__ubuntu> [step__build | step__manifest | step__prune]"
}

function job__ubuntu() {
    function step__build() {
        for image in "${UBUNTU_IMAGE_LIST[@]}"; do
            for file in "${SCRIPT_DIR}/${image}:"*.dockerfile; do
                local image_name="$(basename "${file}" .dockerfile)"
                local manifest_name="${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${image_name}"
                echo "=== ${manifest_name} ==="
                local arch_list=("${IMAGE_ARCH_LIST[@]}")
                if [[ -n "${IMAGE_ARCH}" ]]; then
                    arch_list=("${IMAGE_ARCH}")
                fi
                local build_arg_list=(
                    "IMAGE_REGISTRY=${IMAGE_REGISTRY}"
                    "IMAGE_REPOSITORY_PREFIX=${IMAGE_REPOSITORY_PREFIX}"
                )
                local arg_name
                for arg_name in "${BUILD_ARG_NAME_LIST[@]}"; do
                    if [[ -n "${!arg_name:-}" ]] && grep -q -- "^ARG ${arg_name}=" "${file}"; then
                        build_arg_list+=("${arg_name}=${!arg_name}")
                    fi
                done
                local build_option_list=()
                local build_arg
                for build_arg in "${build_arg_list[@]}"; do
                    build_option_list+=("--build-arg" "${build_arg}")
                done
                local ref_list=()
                for arch in "${arch_list[@]}"; do
                    docker buildx build \
                        "${build_option_list[@]}" \
                        --file "${file}" \
                        --label "org.opencontainers.image.source=${GIT_REPOSITORY_URL}" \
                        --platform "linux/${arch}" \
                        --provenance false \
                        --pull \
                        --push \
                        --sbom false \
                        --tag "${manifest_name}-${arch}" \
                        "${GIT_REPOSITORY_DIR}"
                    ref_list+=("${manifest_name}-${arch}")
                done
                if [[ -z "${IMAGE_ARCH}" ]]; then
                    docker buildx imagetools create --annotation "index:org.opencontainers.image.source=${GIT_REPOSITORY_URL}" --tag "${manifest_name}" "${ref_list[@]}"
                fi
            done
        done
    }

    function step__manifest() {
        for image in "${UBUNTU_IMAGE_LIST[@]}"; do
            for file in "${SCRIPT_DIR}/${image}:"*.dockerfile; do
                local image_name="$(basename "${file}" .dockerfile)"
                local manifest_name="${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${image_name}"
                echo "=== ${manifest_name} ==="
                docker buildx imagetools create --annotation "index:org.opencontainers.image.source=${GIT_REPOSITORY_URL}" --tag "${manifest_name}" "${manifest_name}-amd64" "${manifest_name}-arm64"
            done
        done
    }

    function __prune_package() {
        local arg_package="${1:-}"
        local version_raw=""
        version_raw="$(gh api "${PACKAGE_API_URL}/${arg_package}/versions" --jq '.[] | select((.metadata.container.tags | length) == 0) | .id' --paginate)"
        if [[ -n "${version_raw}" ]]; then
            local version_list=()
            mapfile -t version_list <<< "${version_raw}"
            for version in "${version_list[@]}"; do
                if gh api "${PACKAGE_API_URL}/${arg_package}/versions/${version}" --method DELETE --silent; then
                    echo "prune ${arg_package}: deleted ${version}"
                else
                    echo "prune ${arg_package}: kept ${version} (delete refused)" >&2
                fi
            done
        fi
    }

    function step__prune() {
        for image in "${UBUNTU_IMAGE_LIST[@]}"; do
            __prune_package "${image}"
        done
    }

    function all() {
        step__build
    }

    case "${ARG_STEP}" in
    step__build) step__build ;;
    step__manifest) step__manifest ;;
    step__prune) step__prune ;;
    *) all ;;
    esac
}

case "${ARG_JOB}" in
job__ubuntu) job__ubuntu ;;
*) help ;;
esac
