ARG MIRROR_IMAGE_REGISTRY__DOCKER_IO="docker.io"
ARG MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY="library"
ARG MIRROR_IMAGE_REGISTRY__GHCR_IO="ghcr.io"
ARG MIRROR_IMAGE_REPOSITORY_PREFIX__RUST_CROSS="rust-cross"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_IMAGE_REGISTRY__DOCKER_IO}/${MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY}/rust:slim AS mirror-rust

FROM --platform=${BUILDPLATFORM} ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${BUILDARCH} AS rust-config
ARG MIRROR_ARG__CRATES_IO_INDEX_URL="sparse+https://mirrors.cernet.edu.cn/crates.io-index/"
RUN mkdir -p /usr/local/cargo
RUN tee /usr/local/cargo/config.toml > /dev/null <<EOF
[net]
git-fetch-with-cli = true
[registries]
mirror = { index = "${MIRROR_ARG__CRATES_IO_INDEX_URL}" }
[source]
crates-io = { replace-with = "mirror" }
mirror    = { registry = "${MIRROR_ARG__CRATES_IO_INDEX_URL}" }
EOF

FROM --platform=${BUILDPLATFORM} ${MIRROR_IMAGE_REGISTRY__GHCR_IO}/${MIRROR_IMAGE_REPOSITORY_PREFIX__RUST_CROSS}/cargo-zigbuild:latest AS czb
ARG MIRROR_ENV__RUSTUP_DIST_SERVER="https://mirrors.cernet.edu.cn/rustup"
ARG MIRROR_ENV__RUSTUP_UPDATE_ROOT="https://mirrors.cernet.edu.cn/rustup/rustup"
ENV RUSTUP_DIST_SERVER="${MIRROR_ENV__RUSTUP_DIST_SERVER}"
ENV RUSTUP_UPDATE_ROOT="${MIRROR_ENV__RUSTUP_UPDATE_ROOT}"
COPY --from=rust-config /usr/local/cargo/config.toml /usr/local/cargo/config.toml
RUN rustup target add x86_64-unknown-linux-musl aarch64-unknown-linux-musl
RUN cargo install --force --locked cargo-zigbuild
RUN \
    cd "$(ls -d /usr/local/cargo/registry/src/*/cargo-zigbuild-* | head -1)" && \
    cargo zigbuild --release --target x86_64-unknown-linux-musl && \
    cargo zigbuild --release --target aarch64-unknown-linux-musl && \
    mkdir -p /out/amd64 && \
    mkdir -p /out/arm64 && \
    cp target/x86_64-unknown-linux-musl/release/cargo-zigbuild /out/amd64/cargo-zigbuild && \
    cp target/aarch64-unknown-linux-musl/release/cargo-zigbuild /out/arm64/cargo-zigbuild

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-llvm-zig:24-22-latest-${TARGETARCH} AS runtime
ARG TARGETARCH
ARG MIRROR_ENV__RUSTUP_DIST_SERVER="https://mirrors.cernet.edu.cn/rustup"
ARG MIRROR_ENV__RUSTUP_UPDATE_ROOT="https://mirrors.cernet.edu.cn/rustup/rustup"
ENV CARGO_HOME="/usr/local/cargo"
ENV RUSTUP_DIST_SERVER="${MIRROR_ENV__RUSTUP_DIST_SERVER}"
ENV RUSTUP_HOME="/usr/local/rustup"
ENV RUSTUP_UPDATE_ROOT="${MIRROR_ENV__RUSTUP_UPDATE_ROOT}"
ENV PATH="/usr/local/cargo/bin:${PATH}"
COPY --from=mirror-rust /usr/local/cargo/bin /usr/local/cargo/bin
COPY --from=mirror-rust /usr/local/rustup /usr/local/rustup
COPY --from=rust-config /usr/local/cargo/config.toml /usr/local/cargo/config.toml
COPY --from=czb "/out/${TARGETARCH}/cargo-zigbuild" /usr/local/cargo/bin/cargo-zigbuild
RUN rustup target add x86_64-unknown-linux-gnu aarch64-unknown-linux-gnu x86_64-unknown-linux-musl aarch64-unknown-linux-musl
