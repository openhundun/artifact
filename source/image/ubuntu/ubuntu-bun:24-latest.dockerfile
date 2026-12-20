ARG MIRROR_PREFIX__DOCKER_IO__OVEN="docker.io/oven"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_PREFIX__DOCKER_IO__OVEN}/bun:latest AS mirror-bun

FROM --platform=${BUILDPLATFORM} ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${BUILDARCH} AS bun-config
RUN tee /root/.bunfig.toml > /dev/null <<EOF
[install]
linker   = "hoisted"
lockfile = { save = false }
registry = { url = "https://registry.npmmirror.com" }
EOF

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH} AS runtime
ENV BUN_HOME="/opt/bun"
ENV PATH="${BUN_HOME}/bin:${PATH}"
COPY --from=mirror-bun /usr/local/bin/bun /opt/bun/bin/bun
COPY --from=bun-config /root/.bunfig.toml /root/.bunfig.toml
RUN ln -sfn /opt/bun/bin/bun /opt/bun/bin/bunx
