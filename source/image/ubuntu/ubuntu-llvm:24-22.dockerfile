ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH} AS ubuntu-dev
RUN \
    apt-get update && \
    apt-get install -y --no-install-recommends git && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists && \
    rm -rf /var/cache/apt/archives

FROM --platform=${BUILDPLATFORM} ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${BUILDARCH} AS llvm-config
ARG MIRROR_ARG__LLVM_APT_URL="http://mirrors.cernet.edu.cn/llvm-apt/noble"
ARG MIRROR_ARG__LLVM_APT_GPG_URL="https://apt.llvm.org/llvm-snapshot.gpg.key"
RUN curl -fsSL -o /etc/apt/keyrings/llvm-snapshot.asc "${MIRROR_ARG__LLVM_APT_GPG_URL}"
RUN tee /etc/apt/sources.list.d/llvm.sources > /dev/null <<EOF
Types: deb
URIs: ${MIRROR_ARG__LLVM_APT_URL}
Suites: llvm-toolchain-noble-22
Components: main
Signed-By: /etc/apt/keyrings/llvm-snapshot.asc
EOF

FROM ubuntu-dev AS runtime
ENV SCCACHE_DIR="/data/sccache"
ENV PATH="/usr/lib/llvm-22/bin:${PATH}"
COPY --from=llvm-config /etc/apt/keyrings/llvm-snapshot.asc /etc/apt/keyrings/llvm-snapshot.asc
COPY --from=llvm-config /etc/apt/sources.list.d/llvm.sources /etc/apt/sources.list.d/llvm.sources
RUN \
    apt-get update && \
    apt-get install -y --no-install-recommends ccache clang-22 cmake lld-22 llvm-22 make mold ninja-build pkg-config sccache && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists && \
    rm -rf /var/cache/apt/archives
RUN \
    ln -sfn /usr/lib/llvm-22/bin/clang /usr/local/bin/cc && \
    ln -sfn /usr/lib/llvm-22/bin/ld.lld /usr/local/bin/ld
