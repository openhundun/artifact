ARG MIRROR_IMAGE_REGISTRY__DOCKER_IO="docker.io"
ARG MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY="library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_IMAGE_REGISTRY__DOCKER_IO}/${MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY}/alpine:3.25
ARG MIRROR_ARG__ALPINE_APK_MAIN_URL="https://mirrors.cernet.edu.cn/alpine/v3.25/main"
ARG MIRROR_ARG__ALPINE_APK_COMMUNITY_URL="https://mirrors.cernet.edu.cn/alpine/v3.25/community"
ENV SSL_CERT_FILE="/etc/ssl/certs/ca-certificates.crt"
ENV TIME_STYLE="+%Y-%m-%d %H:%M:%S"
ENV TZ="Asia/Shanghai"
RUN tee /etc/apk/repositories > /dev/null <<EOF
${MIRROR_ARG__ALPINE_APK_MAIN_URL}
${MIRROR_ARG__ALPINE_APK_COMMUNITY_URL}
EOF
RUN apk add --no-cache ca-certificates curl file iproute2 iputils jq libstdc++ lsof netcat-openbsd openssl patch procps-ng tzdata unzip xz zip
