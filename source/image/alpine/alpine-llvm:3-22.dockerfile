ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/alpine:3-${TARGETARCH} AS alpine-dev
RUN apk add --no-cache git

FROM alpine-dev AS runtime
ENV SCCACHE_DIR="/data/sccache"
ENV PATH="/usr/lib/llvm22/bin:${PATH}"
RUN apk add --no-cache ccache clang22 cmake gcc lld22 llvm22 make mold ninja-build pkgconf sccache
RUN \
    ln -sfn /usr/lib/llvm22/bin/clang /usr/local/bin/cc && \
    ln -sfn /usr/bin/ld.lld /usr/local/bin/ld && \
    ln -sfn /usr/lib/ninja-build/bin/ninja /usr/local/bin/ninja
