ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-uv:24-latest-${TARGETARCH} AS ubuntu-uv

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-bun:24-latest-${TARGETARCH} AS ubuntu-bun

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-python:24-3.14-${TARGETARCH} AS runtime
ENV BUN_HOME="/opt/bun"
ENV UV_DEFAULT_INDEX="https://mirrors.cernet.edu.cn/pypi/web/simple"
ENV UV_HOME="/opt/uv"
ENV UV_PYTHON_INSTALL_MIRROR="https://registry.npmmirror.com/-/binary/python-build-standalone"
ENV PATH="${UV_HOME}/bin:${BUN_HOME}/bin:${PATH}"
COPY --from=ubuntu-uv /opt/uv /opt/uv
COPY --from=ubuntu-bun /opt/bun /opt/bun
COPY --from=ubuntu-bun /root/.bunfig.toml /root/.bunfig.toml
