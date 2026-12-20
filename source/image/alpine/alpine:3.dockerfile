ARG MIRROR_PREFIX__DOCKER_IO__LIBRARY="docker.io/library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_PREFIX__DOCKER_IO__LIBRARY}/alpine:3.25
ENV SSL_CERT_FILE="/etc/ssl/certs/ca-certificates.crt"
ENV TIME_STYLE="+%Y-%m-%d %H:%M:%S"
ENV TZ="Asia/Shanghai"
RUN tee /etc/apk/repositories > /dev/null <<EOF
https://mirrors.cernet.edu.cn/alpine/v3.25/main
https://mirrors.cernet.edu.cn/alpine/v3.25/community
EOF
RUN apk add --no-cache ca-certificates curl file iproute2 iputils jq libstdc++ lsof netcat-openbsd openssl patch procps-ng tzdata unzip xz zip
