ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH} AS builder
ARG TARGETARCH
ARG MIRROR_ARG__PYTHON_DOWNLOAD_URL_AMD64="https://registry.npmmirror.com/-/binary/python-build-standalone/20261211/cpython-3.14.11+20261211-x86_64-unknown-linux-gnu-install_only_stripped.tar.gz"
ARG MIRROR_ARG__PYTHON_DOWNLOAD_URL_ARM64="https://registry.npmmirror.com/-/binary/python-build-standalone/20261211/cpython-3.14.11+20261211-aarch64-unknown-linux-gnu-install_only_stripped.tar.gz"
ARG MIRROR_ARG__SETUPTOOLS_WHEEL_URL="https://mirrors.cernet.edu.cn/pypi/web/packages/ef/55/6dc6d6bb953bdfc52519a0059592c52b6e3b8ad51cf8256dffceb55b0610/setuptools-84.2.1-py3-none-any.whl"
ARG MIRROR_ARG__CERTIFI_WHEEL_URL="https://mirrors.cernet.edu.cn/pypi/web/packages/6d/39/5eec3296860b94ac20bb8ed807725b88f6adfab3f343df592afd975f5f86/certifi-2026.11.20-py3-none-any.whl"
RUN \
    PYTHON_DOWNLOAD_URL="$(case "${TARGETARCH}" in amd64) echo "${MIRROR_ARG__PYTHON_DOWNLOAD_URL_AMD64}";; arm64) echo "${MIRROR_ARG__PYTHON_DOWNLOAD_URL_ARM64}";; *) exit 1;; esac)" && \
    curl "${PYTHON_DOWNLOAD_URL}" -fsSL -o /tmp/python-download.tar.gz && \
    mkdir -p /tmp/python-src && \
    tar -xzf /tmp/python-download.tar.gz -C /tmp/python-src --strip-components 1
RUN tee /tmp/patch-pip-vendor.py > /dev/null <<EOF
import hashlib
import json
import os
import shutil
import subprocess
import sys
import typing
import zipfile
def fix_versions(vendor_dir: str) -> None:
    vt: str = os.path.join(vendor_dir, "vendor.txt")
    if os.path.exists(vt):
        with open(vt) as f:
            text: str = f.read()
        text = text.replace("setuptools==70.3.0", "setuptools==84.2.1").replace("certifi==2026.10.23", "certifi==2026.11.20")
        with open(vt, "w") as f:
            f.write(text)
    for bom_name in ("bom.cdx.json", "bom"):
        bom: str = os.path.join(vendor_dir, bom_name)
        if os.path.exists(bom):
            with open(bom) as f:
                data: dict[str, typing.Any] = json.load(f)
            for comp in data.get("components", []):
                if comp.get("name") == "setuptools":
                    comp["version"] = "84.2.1"
                    for key in ("purl", "bom-ref"):
                        if key in comp:
                            comp[key] = comp[key].replace("@70.3.0", "@84.2.1")
                elif comp.get("name") == "certifi":
                    comp["version"] = "2026.11.20"
                    for key in ("purl", "bom-ref"):
                        if key in comp:
                            comp[key] = comp[key].replace("@2026.10.23", "@2026.11.20")
            with open(bom, "w") as f:
                json.dump(data, f)
def swap_into(dest_root: str, name: str, src_tree: str) -> None:
    dst: str = os.path.join(dest_root, "pip", "_vendor", name)
    shutil.rmtree(dst, ignore_errors=True)
    shutil.copytree(src_tree, dst)
    fix_versions(os.path.join(dest_root, "pip", "_vendor"))
def rewrite_record(work: str) -> None:
    record_path: str = os.path.join(work, "pip-26.3.dist-info", "RECORD")
    lines: list[str] = []
    for base, _, files in os.walk(work):
        for f in files:
            full: str = os.path.join(base, f)
            rel: str = os.path.relpath(full, work)
            if not rel.endswith("RECORD"):
                digest: str = hashlib.sha256(open(full, "rb").read()).hexdigest()
                lines.append(f"{rel},sha256={digest},{os.path.getsize(full)}")
    lines.append("pip-26.3.dist-info/RECORD,,")
    with open(record_path, "w") as f:
        f.write("\n".join(lines) + "\n")
def rewrite_bundled_wheel(root: str, name: str, src_tree: str) -> None:
    wheel_path: str = os.path.join(root, "lib", "python3.14", "ensurepip", "_bundled", "pip-26.3-py3-none-any.whl")
    if os.path.exists(wheel_path):
        work: str = os.path.join(root, ".w")
        os.makedirs(work, exist_ok=True)
        with zipfile.ZipFile(wheel_path) as z:
            z.extractall(work)
        swap_into(work, name, src_tree)
        rewrite_record(work)
        tmp: str = wheel_path + ".tmp"
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
            for base, _, files in os.walk(work):
                for f in files:
                    full: str = os.path.join(base, f)
                    z.write(full, os.path.relpath(full, work))
        os.replace(tmp, wheel_path)
        shutil.rmtree(work)
def extract_wheel(whl: str, stage: str, name: str) -> str:
    os.makedirs(stage, exist_ok=True)
    with zipfile.ZipFile(whl) as z:
        z.extractall(stage)
    return os.path.join(stage, name)
def fix_certifi(tree: str) -> None:
    path: str = os.path.join(tree, "core.py")
    if os.path.exists(path):
        with open(path) as f:
            text: str = f.read()
        with open(path, "w") as f:
            f.write(text.replace('"certifi"', '"pip._vendor.certifi"'))
def main() -> None:
    root: str = sys.argv[1]
    site: str = os.path.join(root, "lib", "python3.14", "site-packages")
    tree: str = extract_wheel(sys.argv[2], os.path.join(root, ".certifi"), "certifi")
    shutil.rmtree(os.path.join(tree, "tests"), ignore_errors=True)
    shutil.rmtree(os.path.join(tree, "__pycache__"), ignore_errors=True)
    fix_certifi(tree)
    swap_into(site, "certifi", tree)
    rewrite_bundled_wheel(root, "certifi", tree)
    shutil.rmtree(os.path.join(root, ".certifi"))
    probe: subprocess.CompletedProcess[str] = subprocess.run(
        [
            os.path.join(root, "bin", "python"),
            "-c",
            "import sys, pip._vendor.certifi as c, pip._vendor.msgpack as m, pip._vendor.urllib3 as u; print('python', sys.version.split()[0], '| certifi', c.__version__, '| msgpack', m.version, '| urllib3', getattr(u, '__version__', 'n/a'))",
        ],
        capture_output=True,
        text=True,
    )
    print("vendor probe:", probe.stdout.strip() or probe.stderr.strip())
if __name__ == "__main__":
    main()
EOF
RUN \
    curl "${MIRROR_ARG__SETUPTOOLS_WHEEL_URL}" -fsSL -o /tmp/setuptools-84.2.1-py3-none-any.whl && \
    curl "${MIRROR_ARG__CERTIFI_WHEEL_URL}" -fsSL -o /tmp/certifi-2026.11.20-py3-none-any.whl && \
    /tmp/python-src/bin/pip install --no-index /tmp/setuptools-84.2.1-py3-none-any.whl && \
    /tmp/python-src/bin/python /tmp/patch-pip-vendor.py /tmp/python-src /tmp/certifi-2026.11.20-py3-none-any.whl && \
    rm -rf /tmp/patch-pip-vendor.py && \
    find /tmp/python-src -type d -name __pycache__ -prune -exec rm -rf {} +

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH} AS runtime
ARG MIRROR_ENV__PYPI_INDEX_URL="https://mirrors.cernet.edu.cn/pypi/web/simple"
ARG MIRROR_ENV__PYPI_TRUSTED_HOST=""
ENV PIP_DISABLE_PIP_VERSION_CHECK="1"
ENV PIP_INDEX_URL="${MIRROR_ENV__PYPI_INDEX_URL}"
ENV PIP_TRUSTED_HOST="${MIRROR_ENV__PYPI_TRUSTED_HOST}"
ENV PYTHONDONTWRITEBYTECODE="1"
ENV PYTHONFAULTHANDLER="1"
ENV PATH="/opt/python/bin:${PATH}"
COPY --from=builder /tmp/python-src /opt/python
