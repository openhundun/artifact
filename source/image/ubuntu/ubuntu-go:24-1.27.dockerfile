ARG MIRROR_PREFIX__DOCKER_IO__LIBRARY="docker.io/library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_PREFIX__DOCKER_IO__LIBRARY}/golang:1.27 AS mirror-golang

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH}
ENV CGO_ENABLED="0"
ENV GO111MODULE="on"
ENV GOPROXY="https://goproxy.cn,direct"
ENV GOROOT="/opt/go"
ENV GOTOOLCHAIN="local"
ENV PATH="/opt/go/bin:${PATH}"
COPY --from=mirror-golang /usr/local/go /opt/go
