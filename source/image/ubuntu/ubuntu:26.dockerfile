ARG MIRROR_IMAGE_REGISTRY__DOCKER_IO="docker.io"
ARG MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY="library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_IMAGE_REGISTRY__DOCKER_IO}/${MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY}/ubuntu:26.04
ARG TARGETARCH
ARG MIRROR_ARG__UBUNTU_APT_URL_AMD64="http://mirrors.cernet.edu.cn/ubuntu"
ARG MIRROR_ARG__UBUNTU_APT_URL_ARM64="http://mirrors.cernet.edu.cn/ubuntu-ports"
ENV SSL_CERT_FILE="/etc/ssl/certs/ca-certificates.crt"
ENV TIME_STYLE="+%Y-%m-%d %H:%M:%S"
ENV TZ="Asia/Shanghai"
RUN tee /etc/apt/sources.list.d/ubuntu.sources > /dev/null <<EOF
Types: deb
URIs: $(case "${TARGETARCH}" in amd64) echo "${MIRROR_ARG__UBUNTU_APT_URL_AMD64}";; arm64) echo "${MIRROR_ARG__UBUNTU_APT_URL_ARM64}";; *) exit 1;; esac)
Suites: resolute resolute-updates resolute-backports resolute-security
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
