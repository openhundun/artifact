ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-bun:24-latest-${TARGETARCH} AS ubuntu-bun

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-python-uv:24-3.13-latest-${TARGETARCH} AS runtime
ARG MIRROR_ENV__NPM_CONFIG_REGISTRY="https://registry.npmmirror.com"
ENV BUN_INSTALL="/opt/bun"
ENV NPM_CONFIG_REGISTRY="${MIRROR_ENV__NPM_CONFIG_REGISTRY}"
ENV PATH="${BUN_INSTALL}/bin:${PATH}:/opt/bun/node-fallback-bin"
COPY --from=ubuntu-bun /opt/bun /opt/bun
COPY --from=ubuntu-bun /root/.bunfig.toml /root/.bunfig.toml
