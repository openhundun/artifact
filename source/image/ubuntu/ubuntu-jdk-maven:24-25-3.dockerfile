ARG MIRROR_IMAGE_REGISTRY__DOCKER_IO="docker.io"
ARG MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY="library"
ARG IMAGE_REGISTRY="ghcr.io"
ARG IMAGE_REPOSITORY_PREFIX="openhundun"

FROM ${MIRROR_IMAGE_REGISTRY__DOCKER_IO}/${MIRROR_IMAGE_REPOSITORY_PREFIX__LIBRARY}/maven:3-eclipse-temurin-8 AS mirror-maven

FROM --platform=${BUILDPLATFORM} ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${BUILDARCH} AS maven-config
ARG MIRROR_ARG__MAVEN_PUBLIC_URL="https://maven.aliyun.com/repository/public"
RUN mkdir -p /root/.m2
RUN tee /root/.m2/settings.xml > /dev/null <<EOF
<?xml version="1.0" encoding="UTF-8" ?>
<settings>
    <mirrors>
        <mirror>
            <id>mirror-public</id>
            <mirrorOf>*</mirrorOf>
            <url>${MIRROR_ARG__MAVEN_PUBLIC_URL}</url>
        </mirror>
        <mirror>
            <id>maven-default-http-blocker</id>
            <mirrorOf>external:http:*</mirrorOf>
            <name>Pseudo repository to mirror external repositories initially using HTTP.</name>
            <url>http://0.0.0.0/</url>
            <blocked>false</blocked>
        </mirror>
    </mirrors>
</settings>
EOF

FROM --platform=${BUILDPLATFORM} ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu:24-${BUILDARCH} AS ubuntu-maven
ENV MAVEN_HOME="/opt/maven"
ENV PATH="${MAVEN_HOME}/bin:${PATH}"
COPY --from=mirror-maven /usr/share/maven /opt/maven
COPY --from=maven-config /root/.m2/settings.xml /root/.m2/settings.xml

FROM ${IMAGE_REGISTRY}/${IMAGE_REPOSITORY_PREFIX}/ubuntu-jdk:24-25-${TARGETARCH} AS runtime
ENV MAVEN_HOME="/opt/maven"
ENV PATH="${MAVEN_HOME}/bin:${PATH}"
COPY --from=ubuntu-maven /opt/maven /opt/maven
COPY --from=ubuntu-maven /root/.m2/settings.xml /root/.m2/settings.xml
