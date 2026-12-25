ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-uv:24-latest-${TARGETARCH} AS ubuntu-uv

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-bun:24-latest-${TARGETARCH} AS ubuntu-bun

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-python:24-3.14-${TARGETARCH} AS runtime
ARG MIRROR_ENV__NPM_CONFIG_REGISTRY="https://registry.npmmirror.com"
ARG MIRROR_ENV__PYPI_INDEX_URL="https://mirrors.cernet.edu.cn/pypi/web/simple"
ARG MIRROR_ENV__PYPI_TRUSTED_HOST=""
ARG MIRROR_ENV__UV_PYTHON_INSTALL_MIRROR="https://registry.npmmirror.com/-/binary/python-build-standalone"
ENV BUN_INSTALL="/opt/bun"
ENV NPM_CONFIG_REGISTRY="${MIRROR_ENV__NPM_CONFIG_REGISTRY}"
ENV PIP_INDEX_URL="${MIRROR_ENV__PYPI_INDEX_URL}"
ENV PIP_TRUSTED_HOST="${MIRROR_ENV__PYPI_TRUSTED_HOST}"
ENV UV_DEFAULT_INDEX="${MIRROR_ENV__PYPI_INDEX_URL}"
ENV UV_HOME="/opt/uv"
ENV UV_INSECURE_HOST="${MIRROR_ENV__PYPI_TRUSTED_HOST}"
ENV UV_PYTHON_INSTALL_MIRROR="${MIRROR_ENV__UV_PYTHON_INSTALL_MIRROR}"
ENV PATH="${UV_HOME}/bin:${BUN_INSTALL}/bin:${PATH}:/opt/bun/node-fallback-bin"
COPY --from=ubuntu-uv /opt/uv /opt/uv
COPY --from=ubuntu-bun /opt/bun /opt/bun
COPY --from=ubuntu-bun /root/.bunfig.toml /root/.bunfig.toml
