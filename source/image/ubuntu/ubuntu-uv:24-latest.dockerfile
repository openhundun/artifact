ARG MIRROR_PREFIX__GHCR_IO__ASTRAL_SH="ghcr.io/astral-sh"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_PREFIX__GHCR_IO__ASTRAL_SH}/uv:latest AS mirror-uv

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH} AS runtime
ENV UV_DEFAULT_INDEX="https://mirrors.cernet.edu.cn/pypi/web/simple"
ENV UV_HOME="/opt/uv"
ENV UV_PYTHON_INSTALL_MIRROR="https://registry.npmmirror.com/-/binary/python-build-standalone"
ENV PATH="${UV_HOME}/bin:${PATH}"
COPY --from=mirror-uv /uv /opt/uv/bin/uv
COPY --from=mirror-uv /uvx /opt/uv/bin/uvx
