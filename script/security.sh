#!/usr/bin/env bash
set -euo pipefail

readonly ARG_CMD="${1:-}"
readonly GIT_REPOSITORY_DIR="$(cd "$(dirname "${0}")/.." && pwd)"
readonly IMAGE_REGISTRY="${IMAGE_REGISTRY:-ghcr.io}"
readonly IMAGE_REPOSITORY_PREFIX="${IMAGE_REPOSITORY_PREFIX:-openhundun}"
readonly SCAN_PLATFORM_LIST=("linux/amd64" "linux/arm64")
readonly SCAN_IMAGE_OUTPUT_DIR="${GIT_REPOSITORY_DIR}/out/scan_image"
readonly SCAN_IMAGE_TARGET_FILE="${SCAN_IMAGE_OUTPUT_DIR}/targets.jsonl"
readonly SCAN_IMAGE_FINDING_FILE="${SCAN_IMAGE_OUTPUT_DIR}/findings.jsonl"
readonly SCAN_IMAGE_REPORT_FILE="${SCAN_IMAGE_OUTPUT_DIR}/report.json"
readonly SCAN_IMAGE_ERROR_FILE="${SCAN_IMAGE_OUTPUT_DIR}/scan.stderr"
readonly SCAN_IMAGE_REF_FILE="${SCAN_IMAGE_OUTPUT_DIR}/ref.txt"
readonly SCAN_IMAGE_SUMMARY_FILE="${SCAN_IMAGE_OUTPUT_DIR}/summary.md"
readonly SCAN_CHART_OUTPUT_DIR="${GIT_REPOSITORY_DIR}/out/scan_chart"
readonly SCAN_CHART_TARGET_FILE="${SCAN_CHART_OUTPUT_DIR}/targets.jsonl"
readonly SCAN_CHART_FINDING_FILE="${SCAN_CHART_OUTPUT_DIR}/findings.jsonl"
readonly SCAN_CHART_REPORT_FILE="${SCAN_CHART_OUTPUT_DIR}/report.json"
readonly SCAN_CHART_ERROR_FILE="${SCAN_CHART_OUTPUT_DIR}/scan.stderr"
readonly SCAN_CHART_RAW_FILE="${SCAN_CHART_OUTPUT_DIR}/raw.txt"
readonly SCAN_CHART_SUMMARY_FILE="${SCAN_CHART_OUTPUT_DIR}/summary.md"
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
readonly TRIVY_CONFIG_OPTION_LIST=(
    "--quiet"
    "--cache-dir" "${SCAN_CHART_OUTPUT_DIR}/cache"
    "--format" "json"
    "--output" "${SCAN_CHART_REPORT_FILE}"
    "--timeout" "5m"
    "--severity" "MEDIUM,HIGH,CRITICAL"
)
readonly JQ_PACKAGE_IMAGE='.[] | select(.name | contains("/") | not) | .name'
readonly JQ_PACKAGE_CHART='.[] | select(.name | contains("/")) | .name'
readonly JQ_PACKAGE_TAG='.[].metadata.container.tags[]'
readonly JQ_IMAGE_FINDING='.Results[]? | select(.Class == "os-pkgs" or .Class == "lang-pkgs") | .Vulnerabilities[]? | select(.Severity == "MEDIUM" or .Severity == "HIGH" or .Severity == "CRITICAL") | {row_type:"finding",ref:$ref,platform:$platform,severity:(.Severity // ""),cve_id:(.VulnerabilityID // ""),package:(.PkgName // ""),installed_version:(.InstalledVersion // ""),fixed_version:(.FixedVersion // ""),title:(.Title // ""),link:(.PrimaryURL // "")}'
readonly JQ_IMAGE_COUNT='[.Results[]? | select(.Class == "os-pkgs" or .Class == "lang-pkgs") | .Vulnerabilities[]? | select(.Severity == $severity)] | length'
readonly JQ_IMAGE_TARGET='{row_type:"target",$ref,$platform,$status,$finding_count,$critical,$high,$medium,error:""}'
readonly JQ_IMAGE_TARGET_ERROR='{row_type:"target",$ref,$platform,status:"error",finding_count:"0",critical:"0",high:"0",medium:"0",error:$error}'
readonly JQ_CHART_FINDING='.Results[]? | select(.Class == "config" and .Type == "helm") | .Misconfigurations[]? | select(.Status == "FAIL") | select(.Severity == "MEDIUM" or .Severity == "HIGH" or .Severity == "CRITICAL") | {row_type:"finding",chart:$chart,version:$version,severity:(.Severity // ""),rule_id:(.ID // ""),resource:(.CauseMetadata.Resource // .CauseMetadata.Occurrences[0].Resource // ""),file_line:(if .CauseMetadata.StartLine then ((.CauseMetadata.StartLine | tostring) + "-" + ((.CauseMetadata.EndLine // .CauseMetadata.StartLine) | tostring)) else "" end),title:(.Title // ""),resolution:(.Resolution // .Message // ""),link:(.PrimaryURL // "")}'
readonly JQ_CHART_COUNT='[.Results[]? | select(.Class == "config" and .Type == "helm") | .Misconfigurations[]? | select(.Status == "FAIL" and .Severity == $severity)] | length'
readonly JQ_CHART_TARGET='{row_type:"target",$chart,$version,$status,$finding_count,$critical,$high,$medium,error:""}'
readonly JQ_CHART_TARGET_ERROR='{row_type:"target",$chart,$version,status:"error",finding_count:"0",critical:"0",high:"0",medium:"0",error:$error}'
readonly JQ_GATE_COUNT='[.[] | select(.row_type == "target" and (.status == "error" or (.critical | tonumber) > 0 or (.high | tonumber) > 0))] | length'

function help() {
    echo "usage: ${0} <scan_image | scan_chart>"
}

function __list_image_ref() {
    local package_list_path="/orgs/${IMAGE_REPOSITORY_PREFIX}/packages?package_type=container&per_page=100"
    local package_file="${SCAN_IMAGE_OUTPUT_DIR}/packages.txt"
    local package_status="$(gh api "${package_list_path}" --paginate --jq "${JQ_PACKAGE_IMAGE}" > "${package_file}" && printf "%s" "ok" || printf "%s" "error")"
    if [[ "${package_status}" == "error" ]]; then
        jq -cn \
            --arg ref "package-list" \
            --arg platform "" \
            --arg error "package listing failed for ${IMAGE_REPOSITORY_PREFIX}" \
            "${JQ_IMAGE_TARGET_ERROR}" >> "${SCAN_IMAGE_TARGET_FILE}"
    else
        local version_file="${SCAN_IMAGE_OUTPUT_DIR}/versions.txt"
        local ref_count="0"
        local version_error_count="0"
        local package_list=()
        mapfile -t package_list < "${package_file}"
        for package in "${package_list[@]}"; do
            local version_path="/orgs/${IMAGE_REPOSITORY_PREFIX}/packages/container/${package}/versions?per_page=100"
            local version_status="$(gh api "${version_path}" --paginate --jq "${JQ_PACKAGE_TAG}" > "${version_file}" && printf "%s" "ok" || printf "%s" "error")"
            if [[ "${version_status}" == "error" ]]; then
                ((version_error_count += 1))
                jq -cn \
                    --arg ref "version listing failed for ${package}" \
                    --arg platform "" \
                    --arg error "version listing failed for ${package}" \
                    "${JQ_IMAGE_TARGET_ERROR}" >> "${SCAN_IMAGE_TARGET_FILE}"
            else
                local tag_list=()
                mapfile -t tag_list < "${version_file}"
                for tag in "${tag_list[@]}"; do
                    printf "%s\n" "${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${package}:${tag}" >> "${SCAN_IMAGE_REF_FILE}"
                    ((ref_count += 1))
                done
            fi
        done
        if ((ref_count == 0 && version_error_count == 0)); then
            jq -cn \
                --arg ref "package-list" \
                --arg platform "" \
                --arg error "no tagged container packages listed for ${IMAGE_REPOSITORY_PREFIX}" \
                "${JQ_IMAGE_TARGET_ERROR}" >> "${SCAN_IMAGE_TARGET_FILE}"
        fi
    fi
}

function __scan_image_target() {
    local arg_ref="${1:-}"
    local arg_platform="${2:-}"
    echo "=== ${arg_ref} (${arg_platform}) ==="
    rm -f "${SCAN_IMAGE_REPORT_FILE}" "${SCAN_IMAGE_ERROR_FILE}"
    local scan_status="$(trivy image "${arg_ref}" "${TRIVY_IMAGE_OPTION_LIST[@]}" --platform "${arg_platform}" 2> "${SCAN_IMAGE_ERROR_FILE}" && printf "%s" "ok" || printf "%s" "error")"
    if [[ "${scan_status}" == "error" ]]; then
        local scan_error="$(tr "\n" " " < "${SCAN_IMAGE_ERROR_FILE}" | cut -c1-500)"
        jq -cn \
            --arg ref "${arg_ref}" \
            --arg platform "${arg_platform}" \
            --arg error "${scan_error}" \
            "${JQ_IMAGE_TARGET_ERROR}" >> "${SCAN_IMAGE_TARGET_FILE}"
    else
        local finding_status="$(jq -c --arg ref "${arg_ref}" --arg platform "${arg_platform}" "${JQ_IMAGE_FINDING}" "${SCAN_IMAGE_REPORT_FILE}" >> "${SCAN_IMAGE_FINDING_FILE}" && printf "%s" "ok" || printf "%s" "error")"
        if [[ "${finding_status}" == "error" ]]; then
            jq -cn \
                --arg ref "${arg_ref}" \
                --arg platform "${arg_platform}" \
                --arg error "invalid Trivy JSON" \
                "${JQ_IMAGE_TARGET_ERROR}" >> "${SCAN_IMAGE_TARGET_FILE}"
        else
            local critical="$(jq --arg severity "CRITICAL" "${JQ_IMAGE_COUNT}" "${SCAN_IMAGE_REPORT_FILE}")"
            local high="$(jq --arg severity "HIGH" "${JQ_IMAGE_COUNT}" "${SCAN_IMAGE_REPORT_FILE}")"
            local medium="$(jq --arg severity "MEDIUM" "${JQ_IMAGE_COUNT}" "${SCAN_IMAGE_REPORT_FILE}")"
            local finding_count="$((critical + high + medium))"
            local target_status="clean"
            if ((finding_count > 0)); then
                target_status="findings"
            fi
            jq -cn \
                --arg ref "${arg_ref}" \
                --arg platform "${arg_platform}" \
                --arg status "${target_status}" \
                --arg finding_count "${finding_count}" \
                --arg critical "${critical}" \
                --arg high "${high}" \
                --arg medium "${medium}" \
                "${JQ_IMAGE_TARGET}" >> "${SCAN_IMAGE_TARGET_FILE}"
        fi
    fi
}

function scan_image() {
    rm -rf "${SCAN_IMAGE_OUTPUT_DIR}"
    mkdir -p "${SCAN_IMAGE_OUTPUT_DIR}/cache"
    printf "" > "${SCAN_IMAGE_REF_FILE}"
    printf "%s\n" '{"row_type":"sentinel","ref":"","platform":"","status":"","finding_count":"0","critical":"0","high":"0","medium":"0","error":""}' > "${SCAN_IMAGE_TARGET_FILE}"
    printf "%s\n" '{"row_type":"sentinel","ref":"","platform":"","severity":"","cve_id":"","package":"","installed_version":"","fixed_version":"","title":"","link":""}' > "${SCAN_IMAGE_FINDING_FILE}"
    __list_image_ref
    local ref_list=()
    mapfile -t ref_list < "${SCAN_IMAGE_REF_FILE}"
    for ref in "${ref_list[@]}"; do
        for platform in "${SCAN_PLATFORM_LIST[@]}"; do
            __scan_image_target "${ref}" "${platform}"
        done
    done
    {
        printf "%s\n" "# Image security scan" "" "## Target status" ""
        duckdb -markdown \
            -c "SELECT ref, platform, status, finding_count, critical, high, medium, error FROM read_json_auto('${SCAN_IMAGE_TARGET_FILE}') WHERE row_type = 'target' ORDER BY ref, platform;"
        printf "%s\n" "" "## Image CVE remediation" ""
        duckdb -markdown \
            -c "SELECT severity, cve_id, package, installed_version, fixed_version, string_agg(DISTINCT ref, ', ' ORDER BY ref) AS affected_refs, string_agg(DISTINCT platform, ', ' ORDER BY platform) AS affected_platforms, title, link FROM read_json_auto('${SCAN_IMAGE_FINDING_FILE}') WHERE row_type = 'finding' GROUP BY severity, cve_id, package, installed_version, fixed_version, title, link ORDER BY CASE severity WHEN 'CRITICAL' THEN 1 WHEN 'HIGH' THEN 2 WHEN 'MEDIUM' THEN 3 ELSE 4 END, CASE WHEN fixed_version = '' THEN 1 ELSE 0 END, cve_id, package;"
        printf "%s\n" "" "## Scan errors" ""
        duckdb -markdown \
            -c "SELECT ref, platform, error FROM read_json_auto('${SCAN_IMAGE_TARGET_FILE}') WHERE row_type = 'target' AND status = 'error' ORDER BY ref, platform;"
    } > "${SCAN_IMAGE_SUMMARY_FILE}"
    tee < "${SCAN_IMAGE_SUMMARY_FILE}"
    if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
        tee -a "${GITHUB_STEP_SUMMARY}" < "${SCAN_IMAGE_SUMMARY_FILE}" > /dev/null
    fi
    local gate_count="$(jq -s "${JQ_GATE_COUNT}" "${SCAN_IMAGE_TARGET_FILE}")"
    rm -rf "${SCAN_IMAGE_OUTPUT_DIR}"
    ((gate_count == 0))
}

function __list_chart_target() {
    local package_list_path="/orgs/${IMAGE_REPOSITORY_PREFIX}/packages?package_type=container&per_page=100"
    local package_file="${SCAN_CHART_OUTPUT_DIR}/packages.txt"
    local package_status="$(gh api "${package_list_path}" --paginate --jq "${JQ_PACKAGE_CHART}" > "${package_file}" && printf "%s" "ok" || printf "%s" "error")"
    if [[ "${package_status}" == "error" ]]; then
        jq -cn \
            --arg chart "package-list" \
            --arg version "" \
            --arg error "package listing failed for ${IMAGE_REPOSITORY_PREFIX}" \
            "${JQ_CHART_TARGET_ERROR}" >> "${SCAN_CHART_TARGET_FILE}"
    else
        local version_file="${SCAN_CHART_OUTPUT_DIR}/versions.txt"
        local target_count="0"
        local version_error_count="0"
        local package_list=()
        mapfile -t package_list < "${package_file}"
        for package in "${package_list[@]}"; do
            local version_path="/orgs/${IMAGE_REPOSITORY_PREFIX}/packages/container/${package//\//%2F}/versions?per_page=100"
            local version_status="$(gh api "${version_path}" --paginate --jq "${JQ_PACKAGE_TAG}" > "${version_file}" && printf "%s" "ok" || printf "%s" "error")"
            if [[ "${version_status}" == "error" ]]; then
                ((version_error_count += 1))
                jq -cn \
                    --arg chart "${package}" \
                    --arg version "" \
                    --arg error "version listing failed for ${package}" \
                    "${JQ_CHART_TARGET_ERROR}" >> "${SCAN_CHART_TARGET_FILE}"
            else
                local tag_list=()
                mapfile -t tag_list < "${version_file}"
                for tag in "${tag_list[@]}"; do
                    printf "%s\n" "${package}|${tag}" >> "${SCAN_CHART_RAW_FILE}"
                    ((target_count += 1))
                done
            fi
        done
        if ((target_count == 0 && version_error_count == 0)); then
            jq -cn \
                --arg chart "package-list" \
                --arg version "" \
                --arg error "no tagged chart packages listed for ${IMAGE_REPOSITORY_PREFIX}" \
                "${JQ_CHART_TARGET_ERROR}" >> "${SCAN_CHART_TARGET_FILE}"
        fi
    fi
}

function __scan_chart_target() {
    local arg_chart="${1:-}"
    local arg_version="${2:-}"
    local chart_file="${SCAN_CHART_OUTPUT_DIR}/charts/$(basename "${arg_chart}")-${arg_version}.tgz"
    echo "=== oci://${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${arg_chart}:${arg_version} ==="
    rm -f "${SCAN_CHART_REPORT_FILE}" "${SCAN_CHART_ERROR_FILE}"
    local scan_status="$(helm pull "oci://${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/${arg_chart}" --version "${arg_version}" --destination "${SCAN_CHART_OUTPUT_DIR}/charts" 2> "${SCAN_CHART_ERROR_FILE}" && printf "%s" "ok" || printf "%s" "error")"
    if [[ "${scan_status}" == "ok" ]]; then
        scan_status="$(trivy config "${chart_file}" "${TRIVY_CONFIG_OPTION_LIST[@]}" 2> "${SCAN_CHART_ERROR_FILE}" && printf "%s" "ok" || printf "%s" "error")"
    fi
    if [[ "${scan_status}" == "error" ]]; then
        local scan_error="$(tr "\n" " " < "${SCAN_CHART_ERROR_FILE}" | cut -c1-500)"
        jq -cn \
            --arg chart "${arg_chart}" \
            --arg version "${arg_version}" \
            --arg error "${scan_error}" \
            "${JQ_CHART_TARGET_ERROR}" >> "${SCAN_CHART_TARGET_FILE}"
    else
        local finding_status="$(jq -c --arg chart "${arg_chart}" --arg version "${arg_version}" "${JQ_CHART_FINDING}" "${SCAN_CHART_REPORT_FILE}" >> "${SCAN_CHART_FINDING_FILE}" && printf "%s" "ok" || printf "%s" "error")"
        if [[ "${finding_status}" == "error" ]]; then
            jq -cn \
                --arg chart "${arg_chart}" \
                --arg version "${arg_version}" \
                --arg error "invalid Trivy JSON" \
                "${JQ_CHART_TARGET_ERROR}" >> "${SCAN_CHART_TARGET_FILE}"
        else
            local critical="$(jq --arg severity "CRITICAL" "${JQ_CHART_COUNT}" "${SCAN_CHART_REPORT_FILE}")"
            local high="$(jq --arg severity "HIGH" "${JQ_CHART_COUNT}" "${SCAN_CHART_REPORT_FILE}")"
            local medium="$(jq --arg severity "MEDIUM" "${JQ_CHART_COUNT}" "${SCAN_CHART_REPORT_FILE}")"
            local finding_count="$((critical + high + medium))"
            local target_status="clean"
            if ((finding_count > 0)); then
                target_status="findings"
            fi
            jq -cn \
                --arg chart "${arg_chart}" \
                --arg version "${arg_version}" \
                --arg status "${target_status}" \
                --arg finding_count "${finding_count}" \
                --arg critical "${critical}" \
                --arg high "${high}" \
                --arg medium "${medium}" \
                "${JQ_CHART_TARGET}" >> "${SCAN_CHART_TARGET_FILE}"
        fi
    fi
}

function scan_chart() {
    rm -rf "${SCAN_CHART_OUTPUT_DIR}"
    mkdir -p "${SCAN_CHART_OUTPUT_DIR}/cache" "${SCAN_CHART_OUTPUT_DIR}/charts"
    printf "" > "${SCAN_CHART_RAW_FILE}"
    printf "%s\n" '{"row_type":"sentinel","chart":"","version":"","status":"","finding_count":"0","critical":"0","high":"0","medium":"0","error":""}' > "${SCAN_CHART_TARGET_FILE}"
    printf "%s\n" '{"row_type":"sentinel","chart":"","version":"","severity":"","rule_id":"","resource":"","file_line":"","title":"","resolution":"","link":""}' > "${SCAN_CHART_FINDING_FILE}"
    __list_chart_target
    local raw_list=()
    mapfile -t raw_list < "${SCAN_CHART_RAW_FILE}"
    for raw in "${raw_list[@]}"; do
        local chart="${raw%%|*}"
        local version="${raw##*|}"
        __scan_chart_target "${chart}" "${version}"
    done
    {
        printf "%s\n" "# Chart security scan" "" "## Target status" ""
        duckdb -markdown \
            -c "SELECT chart, version, status, finding_count, critical, high, medium, error FROM read_json_auto('${SCAN_CHART_TARGET_FILE}') WHERE row_type = 'target' ORDER BY chart, version;"
        printf "%s\n" "" "## Chart misconfiguration findings" ""
        duckdb -markdown \
            -c "SELECT chart, version, severity, rule_id, resource, file_line, title, resolution, link FROM read_json_auto('${SCAN_CHART_FINDING_FILE}') WHERE row_type = 'finding' ORDER BY CASE severity WHEN 'CRITICAL' THEN 1 WHEN 'HIGH' THEN 2 WHEN 'MEDIUM' THEN 3 ELSE 4 END, rule_id;"
        printf "%s\n" "" "## Scan errors" ""
        duckdb -markdown \
            -c "SELECT chart, version, error FROM read_json_auto('${SCAN_CHART_TARGET_FILE}') WHERE row_type = 'target' AND status = 'error' ORDER BY chart, version;"
    } > "${SCAN_CHART_SUMMARY_FILE}"
    tee < "${SCAN_CHART_SUMMARY_FILE}"
    if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
        tee -a "${GITHUB_STEP_SUMMARY}" < "${SCAN_CHART_SUMMARY_FILE}" > /dev/null
    fi
    local gate_count="$(jq -s "${JQ_GATE_COUNT}" "${SCAN_CHART_TARGET_FILE}")"
    rm -rf "${SCAN_CHART_OUTPUT_DIR}"
    ((gate_count == 0))
}

function main() {
    case "${ARG_CMD}" in
    scan_image) scan_image ;;
    scan_chart) scan_chart ;;
    *) help ;;
    esac
}

main
