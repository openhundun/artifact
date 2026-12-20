ARG MIRROR_PREFIX__DOCKER_IO__LIBRARY="docker.io/library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_PREFIX__DOCKER_IO__LIBRARY}/ubuntu:24.04
ARG TARGETARCH
ENV SSL_CERT_FILE="/etc/ssl/certs/ca-certificates.crt"
ENV TIME_STYLE="+%Y-%m-%d %H:%M:%S"
ENV TZ="Asia/Shanghai"
RUN tee /etc/apt/sources.list.d/ubuntu.sources > /dev/null <<EOF
Types: deb
URIs: $(case "${TARGETARCH}" in amd64) echo http://mirrors.cernet.edu.cn/ubuntu;; arm64) echo http://mirrors.cernet.edu.cn/ubuntu-ports;; *) exit 1;; esac)
Suites: noble noble-updates noble-backports noble-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
EOF
RUN \
    apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends ca-certificates curl file iproute2 iputils-ping jq libstdc++6 lsof netcat-openbsd openssl patch procps tzdata unzip xz-utils zip && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists && \
    rm -rf /var/cache/apt/archives
