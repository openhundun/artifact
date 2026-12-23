ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM --platform=${BUILDPLATFORM} ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${BUILDARCH} AS cache
ARG TARGETARCH
ARG MIRROR_ARG__ZIG_URL_AMD64="https://ziglang.org/download/0.17.1/zig-x86_64-linux-0.17.1.tar.xz"
ARG MIRROR_ARG__ZIG_URL_ARM64="https://ziglang.org/download/0.17.1/zig-aarch64-linux-0.17.1.tar.xz"
RUN \
    ZIG_URL="$(case "${TARGETARCH}" in amd64) echo "${MIRROR_ARG__ZIG_URL_AMD64}";; arm64) echo "${MIRROR_ARG__ZIG_URL_ARM64}";; *) exit 1;; esac)" && \
    mkdir -p /opt/zig && \
    curl -fsSL -o /tmp/zig.tar.xz "${ZIG_URL}" && \
    tar -C /opt/zig --strip-components 1 --no-same-owner -xJf /tmp/zig.tar.xz && \
    rm -rf /tmp/zig.tar.xz

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-llvm:24-22-${TARGETARCH} AS runtime
ENV PATH="/opt/zig:${PATH}"
COPY --from=cache /opt/zig /opt/zig
