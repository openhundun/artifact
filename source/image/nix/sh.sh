#!/usr/bin/env bash
set -euo pipefail

readonly ARG_JOB="${1:-}"
readonly ARG_STEP="${2:-}"
readonly GIT_REPOSITORY_URL="https://github.com/openhundun/artifact"
readonly GIT_REPOSITORY_DIR="$(cd "$(dirname "${0}")/../../.." && pwd)"
readonly SCRIPT_DIR="$(cd "$(dirname "${0}")" && pwd)"
readonly IMAGE_REGISTRY="${IMAGE_REGISTRY:-ghcr.io}"
readonly IMAGE_REPOSITORY_PREFIX="${IMAGE_REPOSITORY_PREFIX:-openhundun}"
readonly NIX_BIN="/nix/var/nix/profiles/default/bin"
readonly NIX_SYSTEM_ARCH_MAPPING_LIST=(
    "x86_64-linux:amd64"
    "aarch64-linux:arm64"
)

function help() {
    echo "USAGE: ${0} <job__nix> [step__build]"
}

function job__nix() {
    function step__build() {
        export PATH="${NIX_BIN}:${PATH}"
        local image_raw="$(nix eval --apply 'x: builtins.concatStringsSep "\n" (builtins.attrNames x)' --raw "path:${SCRIPT_DIR}#packages.x86_64-linux")"
        local image_list=()
        mapfile -t image_list <<< "${image_raw}"
        for image in "${image_list[@]}"; do
            echo "=== ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${image} ==="
            local ref_list=()
            for mapping in "${NIX_SYSTEM_ARCH_MAPPING_LIST[@]}"; do
                local system="${mapping%%:*}"
                local arch="${mapping#*:}"
                local archive="$(nix build --no-link --print-out-paths "path:${SCRIPT_DIR}#packages.${system}.\"${image}\"")"
                local ref="${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${image}-${arch}"
                skopeo copy --dest-tls-verify=false --format oci --quiet "docker-archive:${archive}" "docker://${ref}"
                ref_list+=("${ref}")
            done
            docker buildx imagetools create --annotation "index:org.opencontainers.image.source=${GIT_REPOSITORY_URL}" --tag "${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${image}" "${ref_list[@]}"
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
job__nix) job__nix ;;
*) help ;;
esac
