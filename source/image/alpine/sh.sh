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
readonly ALPINE_IMAGE_LIST=(
    "alpine"
    "alpine-llvm"
    "alpine-llvm-zig"
    "alpine-llvm-zig-rust"
)

function help() {
    echo "USAGE: ${0} <job__alpine> [step__build]"
}

function job__alpine() {
    function step__build() {
        for image in "${ALPINE_IMAGE_LIST[@]}"; do
            for file in "${SCRIPT_DIR}/${image}:"*.dockerfile; do
                local image_name="$(basename "${file}" .dockerfile)"
                local manifest_name="${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${image_name}"
                echo "=== ${manifest_name} ==="
                local ref_list=()
                for arch in "${IMAGE_ARCH_LIST[@]}"; do
                    docker buildx build \
                        --build-arg IMAGE_REGISTRY="${IMAGE_REGISTRY}" \
                        --build-arg IMAGE_REPOSITORY_PREFIX="${IMAGE_REPOSITORY_PREFIX}" \
                        --file "${file}" \
                        --label "org.opencontainers.image.source=${GIT_REPOSITORY_URL}" \
                        --platform "linux/${arch}" \
                        --provenance false \
                        --push \
                        --sbom false \
                        --tag "${manifest_name}-${arch}" \
                        "${GIT_REPOSITORY_DIR}"
                    ref_list+=("${manifest_name}-${arch}")
                done
                docker buildx imagetools create --annotation "index:org.opencontainers.image.source=${GIT_REPOSITORY_URL}" --tag "${manifest_name}" "${ref_list[@]}"
            done
        done
    }

    function all() {
        step__build
    }

    case "${ARG_STEP}" in
    step__build) step__build ;;
    *) all ;;
    esac
}

case "${ARG_JOB}" in
job__alpine) job__alpine ;;
*) help ;;
esac
