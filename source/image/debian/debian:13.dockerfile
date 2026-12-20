ARG MIRROR_PREFIX__DOCKER_IO__LIBRARY="docker.io/library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_PREFIX__DOCKER_IO__LIBRARY}/debian:13-slim
ENV SSL_CERT_FILE="/etc/ssl/certs/ca-certificates.crt"
ENV TIME_STYLE="+%Y-%m-%d %H:%M:%S"
ENV TZ="Asia/Shanghai"
RUN tee /etc/apt/sources.list.d/debian.sources > /dev/null <<EOF
Types: deb
URIs: http://mirrors.cernet.edu.cn/debian
Suites: trixie trixie-updates trixie-backports
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

Types: deb
URIs: http://mirrors.cernet.edu.cn/debian-security
Suites: trixie-security
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
RUN \
    apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends ca-certificates curl file iproute2 iputils-ping jq libstdc++6 lsof netcat-openbsd openssl patch procps tzdata unzip xz-utils zip && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists && \
    rm -rf /var/cache/apt/archives
