ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM docker.io/library/alpine:3.25
ENV TIME_STYLE="+%Y-%m-%d %H:%M:%S"
ENV TZ="Asia/Shanghai"
RUN tee /etc/apk/repositories > /dev/null <<EOF
https://mirrors.cernet.edu.cn/alpine/v3.25/main
https://mirrors.cernet.edu.cn/alpine/v3.25/community
EOF
RUN apk add --no-cache ca-certificates curl file git iproute2 iputils jq libstdc++ lsof netcat-openbsd openssl patch procps-ng tzdata unzip xz zip
