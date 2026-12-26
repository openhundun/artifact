#!/usr/bin/env bash
set -euo pipefail

readonly ARG_JOB="${1:-}"
readonly ARG_STEP="${2:-}"
readonly GIT_USER_NAME="openhundun-admin"
readonly GIT_USER_EMAIL="openhundun@outlook.com"
readonly GIT_REPOSITORY_DIR="$(cd "$(dirname "${0}")/../../.." && pwd)"
readonly SCRIPT_DIR="$(cd "$(dirname "${0}")" && pwd)"
readonly PRODUCT_DIR="${SCRIPT_DIR}"
readonly PACKAGE_NAME="@oh-my-pi/pi-catalog"

function help() {
    echo "USAGE: ${0} <job__oh-my-pi> [step__generate | step__commit | step__push]"
}

function job__oh-my-pi() {
    function step__generate() {
        local version="${OMP_CATALOG_VERSION:-$(curl -fsSL "https://registry.npmjs.org/@oh-my-pi/pi-catalog" | jq -r '."dist-tags".latest')}"
        local tmp_dir="${GIT_REPOSITORY_DIR}/out/oh-my-pi"
        rm -rf "${tmp_dir}"
        mkdir -p "${tmp_dir}"
        echo '{"name":"omp-models-catalog","private":true}' > "${tmp_dir}/package.json"
        tee "${tmp_dir}/dump-catalog.ts" > /dev/null << "EOF"
import fs from "node:fs";
import { getBundledModels, getBundledProviders } from "@oh-my-pi/pi-catalog/models";
const out: Record<string, unknown> = {};
for (const provider of getBundledProviders()) {
    const models = getBundledModels(provider);
    if (models.length > 0) {
        out[provider] = Object.fromEntries(models.map(model => [model.id, model]));
    }
}
fs.writeFileSync(process.env.CATALOG_OUT!, JSON.stringify(out));
EOF
        echo "=== ${PACKAGE_NAME}@${version} ==="
        (cd "${tmp_dir}" && bun add "${PACKAGE_NAME}@${version}")
        (cd "${tmp_dir}" && CATALOG_OUT="${PRODUCT_DIR}/models.json" bun run dump-catalog.ts)
        rm -rf "${tmp_dir}"
    }

    function step__commit() {
        git -C "${GIT_REPOSITORY_DIR}" add source/json/oh-my-pi/models.json
        git -C "${GIT_REPOSITORY_DIR}" diff --cached --quiet || git -C "${GIT_REPOSITORY_DIR}" -c user.email="${GIT_USER_EMAIL}" -c user.name="${GIT_USER_NAME}" commit -m 1
    }

    function step__push() {
        git -C "${GIT_REPOSITORY_DIR}" push
    }

    function all() {
        step__generate
        step__commit
        step__push
    }

    case "${ARG_STEP}" in
    step__generate) step__generate ;;
    step__commit) step__commit ;;
    step__push) step__push ;;
    *) all ;;
    esac
}

case "${ARG_JOB}" in
job__oh-my-pi) job__oh-my-pi ;;
*) help ;;
esac
