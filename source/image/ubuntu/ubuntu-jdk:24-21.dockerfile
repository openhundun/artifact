ARG MIRROR_IMAGE_REGISTRY__DOCKER_IO="docker.io"
ARG MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY="library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_IMAGE_REGISTRY__DOCKER_IO}/${MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY}/eclipse-temurin:21-jdk AS mirror-eclipse-temurin

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${TARGETARCH}
ENV JAVA_HOME="/opt/jdk"
ENV JDK_JAVA_OPTIONS="--add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.lang.invoke=ALL-UNNAMED --add-opens=java.base/java.lang.reflect=ALL-UNNAMED --add-opens=java.base/java.io=ALL-UNNAMED --add-opens=java.base/java.net=ALL-UNNAMED --add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/java.util=ALL-UNNAMED --add-opens=java.base/java.util.concurrent=ALL-UNNAMED --add-opens=java.base/java.util.concurrent.atomic=ALL-UNNAMED --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED --add-opens=java.base/sun.nio.ch=ALL-UNNAMED --add-opens=java.base/sun.nio.cs=ALL-UNNAMED --add-opens=java.base/sun.security.action=ALL-UNNAMED --add-opens=java.base/sun.util.calendar=ALL-UNNAMED --add-opens=java.security.jgss/sun.security.krb5=ALL-UNNAMED"
ENV PATH="/opt/jdk/bin:${PATH}"
COPY --from=mirror-eclipse-temurin /opt/java/openjdk /opt/jdk
