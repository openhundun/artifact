ARG MIRROR_IMAGE_REGISTRY__DOCKER_IO="docker.io"
ARG MIRROR_IMAGE_REPOSITORY_PREFIX__OVEN="oven"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_IMAGE_REGISTRY__DOCKER_IO}/${MIRROR_IMAGE_REPOSITORY_PREFIX__OVEN}/bun:latest AS mirror-bun

FROM --platform=${BUILDPLATFORM} ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${BUILDARCH} AS bun-config
ARG MIRROR_ENV__NPM_CONFIG_REGISTRY="https://registry.npmmirror.com"
RUN tee /root/.bunfig.toml > /dev/null <<EOF
[install]
linker   = "hoisted"
lockfile = { save = false }
registry = { url = "${MIRROR_ENV__NPM_CONFIG_REGISTRY}" }
EOF

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH} AS runtime
ARG MIRROR_ENV__NPM_CONFIG_REGISTRY="https://registry.npmmirror.com"
ENV BUN_INSTALL="/opt/bun"
ENV NPM_CONFIG_REGISTRY="${MIRROR_ENV__NPM_CONFIG_REGISTRY}"
ENV PATH="${BUN_INSTALL}/bin:${PATH}:/opt/bun/node-fallback-bin"
COPY --from=mirror-bun /usr/local/bin/bun /opt/bun/bin/bun
COPY --from=bun-config /root/.bunfig.toml /root/.bunfig.toml
RUN \
    ln -sfn /opt/bun/bin/bun /opt/bun/bin/bunx && \
    mkdir -p /opt/bun/node-fallback-bin && \
    ln -sfn /opt/bun/bin/bun /opt/bun/node-fallback-bin/node
