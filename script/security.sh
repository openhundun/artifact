#!/usr/bin/env bash
set -euo pipefail

readonly ARG_CMD="${1:-}"
readonly GIT_REPOSITORY_DIR="$(cd "$(dirname "${0}")/.." && pwd)"
readonly IMAGE_REGISTRY="${IMAGE_REGISTRY:-ghcr.io}"
readonly IMAGE_REPOSITORY_PREFIX="${IMAGE_REPOSITORY_PREFIX:-openhundun}"
readonly SCAN_PLATFORM_LIST=("linux/amd64" "linux/arm64")
readonly SCAN_IMAGE_OUTPUT_DIR="${GIT_REPOSITORY_DIR}/out/scan_image"
readonly SCAN_IMAGE_FINDING_FILE="${SCAN_IMAGE_OUTPUT_DIR}/findings.jsonl"
readonly SCAN_IMAGE_REPORT_FILE="${SCAN_IMAGE_OUTPUT_DIR}/report.json"
readonly SCAN_IMAGE_ERROR_FILE="${SCAN_IMAGE_OUTPUT_DIR}/scan.stderr"
readonly SCAN_IMAGE_REF_FILE="${SCAN_IMAGE_OUTPUT_DIR}/ref.txt"
readonly SCAN_IMAGE_CSV_FILE="${SCAN_IMAGE_OUTPUT_DIR}/image-security.csv"
readonly TRIVY_IMAGE_OPTION_LIST=(
    "--quiet"
    "--image-src" "remote"
    "--cache-dir" "${SCAN_IMAGE_OUTPUT_DIR}/cache"
    "--format" "json"
    "--output" "${SCAN_IMAGE_REPORT_FILE}"
    "--scanners" "vuln"
    "--timeout" "15m"
    "--severity" "MEDIUM,HIGH,CRITICAL"
)
readonly JQ_IMAGE_FINDING='.Results[]? | select(.Class == "os-pkgs" or .Class == "lang-pkgs") | .Vulnerabilities[]? | . as $v | ($v.CVSS // {}) as $cvss | ([$cvss.nvd.V3Score, (if $v.SeveritySource then $cvss[$v.SeveritySource].V3Score else null end)] | map(select(. != null))) as $preferred | ([$cvss[] | .V3Score | select(. != null)] | max) as $fallback | ($preferred[0] // $fallback) as $score | (if $score == null then ($v.Severity // "") elif $score >= 9 then "CRITICAL" elif $score >= 7 then "HIGH" elif $score >= 4 then "MEDIUM" elif $score > 0 then "LOW" else "UNKNOWN" end) as $severity | {row_type:"row",image:$image,platform:$platform,severity:$severity,cvss3_score:($score // ""),cve_id:($v.VulnerabilityID // ""),package:($v.PkgName // ""),installed_version:($v.InstalledVersion // ""),fixed_version:($v.FixedVersion // ""),link:($v.PrimaryURL // ""),error:""}'
readonly JQ_IMAGE_CSV='map(select(.row_type == "row")) | sort_by(.image, .platform, ({"CRITICAL":0,"HIGH":1,"MEDIUM":2,"LOW":3,"UNKNOWN":4,"ERROR":5}[.severity] // 9), .cve_id, .package, .installed_version) | .[] | [.image, .platform, .severity, .cvss3_score, .cve_id, .package, .installed_version, .fixed_version, .link, .error] | @csv'
readonly JQ_GATE_COUNT='[.[] | select(.row_type == "row" and (.severity == "CRITICAL" or .severity == "HIGH" or .error != ""))] | length'

function help() {
    echo "usage: ${0} <scan_image | publish_image>"
}

function __append_error_row() {
    local arg_image="${1:-}"
    local arg_platform="${2:-}"
    local arg_error="${3:-}"
    jq -cn \
        --arg image "${arg_image}" \
        --arg platform "${arg_platform}" \
        --arg error "${arg_error}" \
        '{row_type:"row",image:$image,platform:$platform,severity:"ERROR",cvss3_score:"",cve_id:"",package:"",installed_version:"",fixed_version:"",link:"",error:$error}' >> "${SCAN_IMAGE_FINDING_FILE}"
}

function __list_registry_tag() {
    local arg_repository="${1:-}"
    local token="$(curl -fsS "https://${IMAGE_REGISTRY}/token?service=${IMAGE_REGISTRY}&scope=repository:${IMAGE_REPOSITORY_PREFIX}/${arg_repository}:pull" | jq -r '.token')"
    curl -fsS -H "Authorization: Bearer ${token}" "https://${IMAGE_REGISTRY}/v2/${IMAGE_REPOSITORY_PREFIX}/${arg_repository}/tags/list" | jq -r '.tags // [] | .[]'
}

function __list_image_package() {
    local dockerfile
    for dockerfile in "${GIT_REPOSITORY_DIR}"/source/image/*/*.dockerfile; do
        local dockerfile_name="$(basename "${dockerfile}" .dockerfile)"
        printf "%s\n" "${dockerfile_name%%:*}"
    done
    awk '
        /^[[:space:]]*stackList = \[/ {
            in_stack = 1
            next
        }
        /^[[:space:]]*\];/ {
            in_stack = 0
            next
        }
        in_stack {
            name = ""
            rest = $0
            while (match(rest, /"[^"]+"/)) {
                word = substr(rest, RSTART + 1, RLENGTH - 2)
                name = name == "" ? word : name "-" word
                rest = substr(rest, RSTART + RLENGTH)
            }
            if (name != "") {
                print name
            }
        }
    ' "${GIT_REPOSITORY_DIR}/source/image/nix/flake.nix"
}

function __list_image_ref() {
    local package_list=()
    mapfile -t package_list < <(__list_image_package | sort -u)
    local ref_count="0"
    local package_error_count="0"
    local package
    for package in "${package_list[@]}"; do
        local tag_file="${SCAN_IMAGE_OUTPUT_DIR}/tags.txt"
        if ! __list_registry_tag "${package}" > "${tag_file}"; then
            ((package_error_count += 1))
            __append_error_row "${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${package}" "" "tag listing failed for ${package}"
            continue
        fi
        local tag_list=()
        mapfile -t tag_list < "${tag_file}"
        local tag
        for tag in "${tag_list[@]}"; do
            case "${tag}" in
            *-amd64 | *-arm64) continue ;;
            esac
            printf "%s\n" "${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${package}:${tag}" >> "${SCAN_IMAGE_REF_FILE}"
            ((ref_count += 1))
        done
    done
    if ((ref_count == 0 && package_error_count == 0)); then
        __append_error_row "image-list" "" "no tagged images discovered for ${IMAGE_REPOSITORY_PREFIX}"
    fi
}

function __scan_image_target() {
    local arg_image="${1:-}"
    local arg_platform="${2:-}"
    echo "=== ${arg_image} (${arg_platform}) ==="
    rm -f "${SCAN_IMAGE_REPORT_FILE}" "${SCAN_IMAGE_ERROR_FILE}"
    local scan_status="$(trivy image "${arg_image}" "${TRIVY_IMAGE_OPTION_LIST[@]}" --platform "${arg_platform}" > /dev/null 2> "${SCAN_IMAGE_ERROR_FILE}" && printf "%s" "ok" || printf "%s" "error")"
    if [[ "${scan_status}" == "error" ]]; then
        local scan_error="$(tr "\n" " " < "${SCAN_IMAGE_ERROR_FILE}" | cut -c1-500)"
        __append_error_row "${arg_image}" "${arg_platform}" "${scan_error}"
        return
    fi
    local finding_status="$(jq -c --arg image "${arg_image}" --arg platform "${arg_platform}" "${JQ_IMAGE_FINDING}" "${SCAN_IMAGE_REPORT_FILE}" >> "${SCAN_IMAGE_FINDING_FILE}" && printf "%s" "ok" || printf "%s" "error")"
    if [[ "${finding_status}" == "error" ]]; then
        __append_error_row "${arg_image}" "${arg_platform}" "invalid Trivy JSON"
    fi
}

function scan_image() {
    rm -rf "${SCAN_IMAGE_OUTPUT_DIR}"
    mkdir -p "${SCAN_IMAGE_OUTPUT_DIR}/cache"
    printf "" > "${SCAN_IMAGE_REF_FILE}"
    printf "" > "${SCAN_IMAGE_FINDING_FILE}"
    __list_image_ref
    local image_list=()
    mapfile -t image_list < "${SCAN_IMAGE_REF_FILE}"
    for image in "${image_list[@]}"; do
        for platform in "${SCAN_PLATFORM_LIST[@]}"; do
            __scan_image_target "${image}" "${platform}"
        done
    done
    {
        printf "%s\n" "image,platform,severity,cvss3_score,cve_id,package,installed_version,fixed_version,link,error"
        jq -rs "${JQ_IMAGE_CSV}" "${SCAN_IMAGE_FINDING_FILE}"
    } > "${SCAN_IMAGE_CSV_FILE}"
    local gate_count="$(jq -s "${JQ_GATE_COUNT}" "${SCAN_IMAGE_FINDING_FILE}")"
    ((gate_count == 0))
}

function publish_image() {
    gh release upload latest --clobber "${SCAN_IMAGE_CSV_FILE}"
    rm -rf "${SCAN_IMAGE_OUTPUT_DIR}"
}

function main() {
    case "${ARG_CMD}" in
    scan_image) scan_image ;;
    publish_image) publish_image ;;
    *) help ;;
    esac
}

main
