# artifact

## image

#### topology

```mermaid
flowchart TB
    subgraph MIRROR["MIRROR"]
        subgraph M_DOCKER_LIBRARY["docker.io/library"]
            M_ALPINE["docker.io/library/alpine:3.25"]
            M_DEBIAN["docker.io/library/debian:13-slim"]
            M_UBUNTU["docker.io/library/ubuntu:24.04<br/>docker.io/library/ubuntu:26.04"]
            M_GOLANG["docker.io/library/golang:1.27"]
            M_TEMURIN["docker.io/library/eclipse-temurin:8-jdk<br/>docker.io/library/eclipse-temurin:17-jdk<br/>docker.io/library/eclipse-temurin:21-jdk<br/>docker.io/library/eclipse-temurin:25-jdk"]
            M_MAVEN["docker.io/library/maven:3-eclipse-temurin-8"]
            M_RUST_LIBRARY["docker.io/library/rust:alpine<br/>docker.io/library/rust:slim"]
        end
        subgraph M_DOCKER_OVEN["docker.io/oven"]
            M_BUN["docker.io/oven/bun:latest<br/>docker.io/oven/bun:1.4"]
        end
        subgraph M_DOCKER_RUSTLANG["docker.io/rustlang"]
            M_RUST_RUSTLANG["docker.io/rustlang/rust:nightly-alpine<br/>docker.io/rustlang/rust:nightly-slim"]
        end
        subgraph M_GHCR_ASTRAL_SH["ghcr.io/astral-sh"]
            M_UV["ghcr.io/astral-sh/uv:latest<br/>ghcr.io/astral-sh/uv:0.12"]
        end
        subgraph M_GHCR_RUST_CROSS["ghcr.io/rust-cross"]
            M_CZB["ghcr.io/rust-cross/cargo-zigbuild:latest"]
        end
    end

    subgraph OS["OS"]
        O_NIX["nix:2"]
        O_ALPINE["alpine:3"]
        O_DEBIAN["debian:13"]
        O_UBUNTU["ubuntu:24<br/>ubuntu:26"]
    end

    subgraph TOOLCHAIN["TOOLCHAIN"]
        subgraph T_NIX["NIX"]
            T_NIX_GO["nix-go:2-1.27"]
            T_NIX_PYTHON["nix-python:2-3.13<br/>nix-python:2-3.14"]
            T_NIX_UV["nix-uv:2-latest"]
            T_NIX_BUN["nix-bun:2-latest"]
            T_NIX_JDK["nix-jdk:2-8<br/>nix-jdk:2-17<br/>nix-jdk:2-21<br/>nix-jdk:2-25"]
            T_NIX_PYTHON_UV["nix-python-uv:2-3.13-latest<br/>nix-python-uv:2-3.14-latest"]
            T_NIX_UV_BUN["nix-uv-bun:2-latest-latest"]
            T_NIX_JDK_MAVEN["nix-jdk-maven:2-8-3<br/>nix-jdk-maven:2-17-3<br/>nix-jdk-maven:2-21-3<br/>nix-jdk-maven:2-25-3"]
            T_NIX_PYTHON_UV_BUN["nix-python-uv-bun:2-3.13-latest-latest<br/>nix-python-uv-bun:2-3.14-latest-latest"]
        end
        subgraph T_ALPINE["ALPINE"]
            T_ALPINE_LLVM["alpine-llvm:3-21<br/>alpine-llvm:3-22"]
            T_ALPINE_LLVM_ZIG["alpine-llvm-zig:3-22-latest"]
            T_ALPINE_LLVM_ZIG_RUST["alpine-llvm-zig-rust:3-22-latest-stable<br/>alpine-llvm-zig-rust:3-22-latest-nightly"]
        end
        subgraph T_UBUNTU["UBUNTU"]
            T_UBUNTU_LLVM["ubuntu-llvm:24-21<br/>ubuntu-llvm:24-22"]
            T_UBUNTU_GO["ubuntu-go:24-1.27"]
            T_UBUNTU_PYTHON["ubuntu-python:24-3.13<br/>ubuntu-python:24-3.14"]
            T_UBUNTU_UV["ubuntu-uv:24-latest<br/>ubuntu-uv:24-0.12"]
            T_UBUNTU_BUN["ubuntu-bun:24-latest<br/>ubuntu-bun:24-1.4"]
            T_UBUNTU_JDK["ubuntu-jdk:24-8<br/>ubuntu-jdk:24-17<br/>ubuntu-jdk:24-21<br/>ubuntu-jdk:24-25"]
            T_UBUNTU_LLVM_ZIG["ubuntu-llvm-zig:24-22-latest"]
            T_UBUNTU_LLVM_ZIG_RUST["ubuntu-llvm-zig-rust:24-22-latest-stable<br/>ubuntu-llvm-zig-rust:24-22-latest-nightly"]
            T_UBUNTU_JDK_MAVEN["ubuntu-jdk-maven:24-8-3<br/>ubuntu-jdk-maven:24-17-3<br/>ubuntu-jdk-maven:24-21-3<br/>ubuntu-jdk-maven:24-25-3"]
            T_UBUNTU_PYTHON_UV["ubuntu-python-uv:24-3.13-latest<br/>ubuntu-python-uv:24-3.14-latest"]
            T_UBUNTU_UV_BUN["ubuntu-uv-bun:24-latest-latest"]
            T_UBUNTU_PYTHON_UV_BUN["ubuntu-python-uv-bun:24-3.13-latest-latest<br/>ubuntu-python-uv-bun:24-3.14-latest-latest"]
        end
    end

    O_NIX -.-> T_NIX_GO
    O_NIX -.-> T_NIX_PYTHON
    O_NIX -.-> T_NIX_UV
    O_NIX -.-> T_NIX_BUN
    O_NIX -.-> T_NIX_JDK
    T_NIX_PYTHON -.-> T_NIX_PYTHON_UV
    T_NIX_UV -.-> T_NIX_PYTHON_UV
    T_NIX_UV -.-> T_NIX_UV_BUN
    T_NIX_BUN -.-> T_NIX_UV_BUN
    T_NIX_JDK -.-> T_NIX_JDK_MAVEN
    T_NIX_PYTHON -.-> T_NIX_PYTHON_UV_BUN
    T_NIX_UV -.-> T_NIX_PYTHON_UV_BUN
    T_NIX_BUN -.-> T_NIX_PYTHON_UV_BUN

    M_ALPINE --> O_ALPINE
    M_RUST_LIBRARY -.-> T_ALPINE_LLVM_ZIG_RUST
    M_RUST_RUSTLANG -.-> T_ALPINE_LLVM_ZIG_RUST
    M_CZB -.-> T_ALPINE_LLVM_ZIG_RUST
    O_ALPINE --> T_ALPINE_LLVM
    T_ALPINE_LLVM --> T_ALPINE_LLVM_ZIG
    T_ALPINE_LLVM_ZIG --> T_ALPINE_LLVM_ZIG_RUST

    M_DEBIAN --> O_DEBIAN

    M_UBUNTU --> O_UBUNTU
    M_GOLANG -.-> T_UBUNTU_GO
    M_BUN -.-> T_UBUNTU_BUN
    M_UV -.-> T_UBUNTU_UV
    M_TEMURIN -.-> T_UBUNTU_JDK
    M_MAVEN -.-> T_UBUNTU_JDK_MAVEN
    M_RUST_LIBRARY -.-> T_UBUNTU_LLVM_ZIG_RUST
    M_RUST_RUSTLANG -.-> T_UBUNTU_LLVM_ZIG_RUST
    M_CZB -.-> T_UBUNTU_LLVM_ZIG_RUST
    O_UBUNTU --> T_UBUNTU_LLVM
    O_UBUNTU --> T_UBUNTU_GO
    O_UBUNTU --> T_UBUNTU_PYTHON
    O_UBUNTU --> T_UBUNTU_UV
    O_UBUNTU --> T_UBUNTU_BUN
    O_UBUNTU --> T_UBUNTU_JDK
    T_UBUNTU_LLVM --> T_UBUNTU_LLVM_ZIG
    T_UBUNTU_LLVM_ZIG --> T_UBUNTU_LLVM_ZIG_RUST
    T_UBUNTU_PYTHON --> T_UBUNTU_PYTHON_UV
    T_UBUNTU_UV -.-> T_UBUNTU_PYTHON_UV
    T_UBUNTU_PYTHON_UV --> T_UBUNTU_PYTHON_UV_BUN
    T_UBUNTU_UV --> T_UBUNTU_UV_BUN
    T_UBUNTU_BUN -.-> T_UBUNTU_UV_BUN
    T_UBUNTU_BUN -.-> T_UBUNTU_PYTHON_UV_BUN
    T_UBUNTU_JDK --> T_UBUNTU_JDK_MAVEN
```

#### image/nix

| name                                                        | desc |
| ----------------------------------------------------------- | ---- |
| `ghcr.io/openhundun/nix:2`                                  |      |
| `ghcr.io/openhundun/nix-go:2-1.27`                          |      |
| `ghcr.io/openhundun/nix-python:2-3.13`                      |      |
| `ghcr.io/openhundun/nix-python:2-3.14`                      |      |
| `ghcr.io/openhundun/nix-uv:2-latest`                        |      |
| `ghcr.io/openhundun/nix-bun:2-latest`                       |      |
| `ghcr.io/openhundun/nix-jdk:2-8`                            |      |
| `ghcr.io/openhundun/nix-jdk:2-17`                           |      |
| `ghcr.io/openhundun/nix-jdk:2-21`                           |      |
| `ghcr.io/openhundun/nix-jdk:2-25`                           |      |
| `ghcr.io/openhundun/nix-python-uv:2-3.13-latest`            |      |
| `ghcr.io/openhundun/nix-python-uv:2-3.14-latest`            |      |
| `ghcr.io/openhundun/nix-uv-bun:2-latest-latest`             |      |
| `ghcr.io/openhundun/nix-jdk-maven:2-8-3`                    |      |
| `ghcr.io/openhundun/nix-jdk-maven:2-17-3`                   |      |
| `ghcr.io/openhundun/nix-jdk-maven:2-21-3`                   |      |
| `ghcr.io/openhundun/nix-jdk-maven:2-25-3`                   |      |
| `ghcr.io/openhundun/nix-python-uv-bun:2-3.13-latest-latest` |      |
| `ghcr.io/openhundun/nix-python-uv-bun:2-3.14-latest-latest` |      |

#### image/alpine

| name                                                          | desc |
| ------------------------------------------------------------- | ---- |
| `ghcr.io/openhundun/alpine:3`                                 |      |
| `ghcr.io/openhundun/alpine-llvm:3-21`                         |      |
| `ghcr.io/openhundun/alpine-llvm:3-22`                         |      |
| `ghcr.io/openhundun/alpine-llvm-zig:3-22-latest`              |      |
| `ghcr.io/openhundun/alpine-llvm-zig-rust:3-22-latest-stable`  |      |
| `ghcr.io/openhundun/alpine-llvm-zig-rust:3-22-latest-nightly` |      |

#### image/debian

| name                           | desc |
| ------------------------------ | ---- |
| `ghcr.io/openhundun/debian:13` |      |

#### image/ubuntu

| name                                                            | desc |
| --------------------------------------------------------------- | ---- |
| `ghcr.io/openhundun/ubuntu:24`                                  |      |
| `ghcr.io/openhundun/ubuntu:26`                                  |      |
| `ghcr.io/openhundun/ubuntu-llvm:24-21`                          |      |
| `ghcr.io/openhundun/ubuntu-llvm:24-22`                          |      |
| `ghcr.io/openhundun/ubuntu-go:24-1.27`                          |      |
| `ghcr.io/openhundun/ubuntu-python:24-3.13`                      |      |
| `ghcr.io/openhundun/ubuntu-python:24-3.14`                      |      |
| `ghcr.io/openhundun/ubuntu-uv:24-0.12`                          |      |
| `ghcr.io/openhundun/ubuntu-uv:24-latest`                        |      |
| `ghcr.io/openhundun/ubuntu-bun:24-1.4`                          |      |
| `ghcr.io/openhundun/ubuntu-bun:24-latest`                       |      |
| `ghcr.io/openhundun/ubuntu-jdk:24-8`                            |      |
| `ghcr.io/openhundun/ubuntu-jdk:24-17`                           |      |
| `ghcr.io/openhundun/ubuntu-jdk:24-21`                           |      |
| `ghcr.io/openhundun/ubuntu-jdk:24-25`                           |      |
| `ghcr.io/openhundun/ubuntu-llvm-zig:24-22-latest`               |      |
| `ghcr.io/openhundun/ubuntu-jdk-maven:24-8-3`                    |      |
| `ghcr.io/openhundun/ubuntu-jdk-maven:24-17-3`                   |      |
| `ghcr.io/openhundun/ubuntu-jdk-maven:24-21-3`                   |      |
| `ghcr.io/openhundun/ubuntu-jdk-maven:24-25-3`                   |      |
| `ghcr.io/openhundun/ubuntu-python-uv:24-3.13-latest`            |      |
| `ghcr.io/openhundun/ubuntu-python-uv:24-3.14-latest`            |      |
| `ghcr.io/openhundun/ubuntu-uv-bun:24-latest-latest`             |      |
| `ghcr.io/openhundun/ubuntu-llvm-zig-rust:24-22-latest-stable`   |      |
| `ghcr.io/openhundun/ubuntu-llvm-zig-rust:24-22-latest-nightly`  |      |
| `ghcr.io/openhundun/ubuntu-python-uv-bun:24-3.13-latest-latest` |      |
| `ghcr.io/openhundun/ubuntu-python-uv-bun:24-3.14-latest-latest` |      |

## chart

| name                                     | desc |
| ---------------------------------------- | ---- |
| `oci://ghcr.io/openhundun/charts/mihomo` |      |
| `oci://ghcr.io/openhundun/charts/oracle` |      |

## deb

| name                                                                                                                               | desc |
| ---------------------------------------------------------------------------------------------------------------------------------- | ---- |
| [`rndis-host_1.0.0-1_all.deb`](https://github.com/openhundun/artifact/releases/download/latest/rndis-host_1.0.0-1_all.deb)         |      |
| [`rtl8852bu_1.19.21-86-1_all.deb`](https://github.com/openhundun/artifact/releases/download/latest/rtl8852bu_1.19.21-86-1_all.deb) |      |

## schema

| name                                                                                                                                  | desc |
| ------------------------------------------------------------------------------------------------------------------------------------- | ---- |
| [`oh-my-pi/config.schema.json`](https://raw.githubusercontent.com/openhundun/artifact/main/source/schema/oh-my-pi/config.schema.json) |      |

## json

| name                                                                                                                  | desc |
| --------------------------------------------------------------------------------------------------------------------- | ---- |
| [`oh-my-pi/models.json`](https://raw.githubusercontent.com/openhundun/artifact/main/source/json/oh-my-pi/models.json) |      |
