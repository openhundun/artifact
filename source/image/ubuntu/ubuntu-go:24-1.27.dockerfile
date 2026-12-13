ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH}
ENV CGO_ENABLED="0"
ENV GO111MODULE="on"
ENV GOPROXY="https://goproxy.cn,direct"
ENV GOROOT="/opt/go"
ENV GOTOOLCHAIN="local"
ENV PATH="/opt/go/bin:${PATH}"
COPY --from=docker.io/library/golang:1.27 /usr/local/go /opt/go
