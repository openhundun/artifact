# artifact

## image

#### Topology

<details>
<summary>Mermaid</summary>

```mermaid
flowchart TB
    subgraph MIRROR["MIRROR"]
        subgraph M_DOCKER_LIBRARY["docker.io/library"]
            M_ALPINE_IMG["docker.io/library/alpine:3.25"]
            M_DEBIAN_IMG["docker.io/library/debian:13-slim"]
            M_UBUNTU_IMG["docker.io/library/ubuntu:24.04<br/>docker.io/library/ubuntu:26.04"]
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
        NIX_BASE["nix:2"]
        ALPINE["alpine:3"]
        DEBIAN["debian:13"]
        UBUNTU["ubuntu:24<br/>ubuntu:26"]
    end

    subgraph TOOLCHAIN["TOOLCHAIN"]
        subgraph T_NIX["NIX"]
            NIX_GO["nix-go:2-1.27"]
            NIX_PYTHON["nix-python:2-3.13<br/>nix-python:2-3.14"]
            NIX_UV["nix-uv:2-latest"]
            NIX_BUN["nix-bun:2-latest"]
            NIX_JDK["nix-jdk:2-8<br/>nix-jdk:2-17<br/>nix-jdk:2-21<br/>nix-jdk:2-25"]
            NIX_PYTHON_UV["nix-python-uv:2-3.13-latest<br/>nix-python-uv:2-3.14-latest"]
            NIX_JDK_MAVEN["nix-jdk-maven:2-8-3<br/>nix-jdk-maven:2-17-3<br/>nix-jdk-maven:2-21-3<br/>nix-jdk-maven:2-25-3"]
            NIX_PYTHON_UV_BUN["nix-python-uv-bun:2-3.13-latest-latest<br/>nix-python-uv-bun:2-3.14-latest-latest"]
        end
        subgraph T_ALPINE["ALPINE"]
            ALPINE_LLVM["alpine-llvm:3-21<br/>alpine-llvm:3-22"]
            ALPINE_LLVM_ZIG["alpine-llvm-zig:3-22-latest"]
            ALPINE_LLVM_ZIG_RUST["alpine-llvm-zig-rust:3-22-latest-stable<br/>alpine-llvm-zig-rust:3-22-latest-nightly"]
        end
        subgraph T_DEBIAN["DEBIAN"]
        end
        subgraph T_UBUNTU["UBUNTU"]
            UBUNTU_LLVM["ubuntu-llvm:24-21<br/>ubuntu-llvm:24-22"]
            UBUNTU_GO["ubuntu-go:24-1.27"]
            UBUNTU_PYTHON["ubuntu-python:24-3.13<br/>ubuntu-python:24-3.14"]
            UBUNTU_UV["ubuntu-uv:24-latest<br/>ubuntu-uv:24-0.12"]
            UBUNTU_BUN["ubuntu-bun:24-latest<br/>ubuntu-bun:24-1.4"]
            UBUNTU_JDK["ubuntu-jdk:24-8<br/>ubuntu-jdk:24-17<br/>ubuntu-jdk:24-21<br/>ubuntu-jdk:24-25"]
            UBUNTU_LLVM_ZIG["ubuntu-llvm-zig:24-22-latest"]
            UBUNTU_LLVM_ZIG_RUST["ubuntu-llvm-zig-rust:24-22-latest-stable<br/>ubuntu-llvm-zig-rust:24-22-latest-nightly"]
            UBUNTU_JDK_MAVEN["ubuntu-jdk-maven:24-8-3<br/>ubuntu-jdk-maven:24-17-3<br/>ubuntu-jdk-maven:24-21-3<br/>ubuntu-jdk-maven:24-25-3"]
            UBUNTU_PYTHON_UV_BUN["ubuntu-python-uv-bun:24-3.13-latest-latest<br/>ubuntu-python-uv-bun:24-3.14-latest-latest"]
        end
    end

    NIX_BASE -.-> NIX_GO
    NIX_BASE -.-> NIX_PYTHON
    NIX_BASE -.-> NIX_UV
    NIX_BASE -.-> NIX_BUN
    NIX_BASE -.-> NIX_JDK
    NIX_PYTHON -.-> NIX_PYTHON_UV
    NIX_UV -.-> NIX_PYTHON_UV
    NIX_JDK -.-> NIX_JDK_MAVEN
    NIX_PYTHON -.-> NIX_PYTHON_UV_BUN
    NIX_UV -.-> NIX_PYTHON_UV_BUN
    NIX_BUN -.-> NIX_PYTHON_UV_BUN

    M_ALPINE_IMG --> ALPINE
    M_RUST_LIBRARY -.-> ALPINE_LLVM_ZIG_RUST
    M_RUST_RUSTLANG -.-> ALPINE_LLVM_ZIG_RUST
    M_CZB -.-> ALPINE_LLVM_ZIG_RUST
    ALPINE --> ALPINE_LLVM
    ALPINE_LLVM --> ALPINE_LLVM_ZIG
    ALPINE_LLVM_ZIG --> ALPINE_LLVM_ZIG_RUST

    M_DEBIAN_IMG --> DEBIAN

    M_UBUNTU_IMG --> UBUNTU
    M_GOLANG -.-> UBUNTU_GO
    M_BUN -.-> UBUNTU_BUN
    M_UV -.-> UBUNTU_UV
    M_TEMURIN -.-> UBUNTU_JDK
    M_MAVEN -.-> UBUNTU_JDK_MAVEN
    M_RUST_LIBRARY -.-> UBUNTU_LLVM_ZIG_RUST
    M_RUST_RUSTLANG -.-> UBUNTU_LLVM_ZIG_RUST
    M_CZB -.-> UBUNTU_LLVM_ZIG_RUST
    UBUNTU --> UBUNTU_LLVM
    UBUNTU --> UBUNTU_GO
    UBUNTU --> UBUNTU_PYTHON
    UBUNTU --> UBUNTU_UV
    UBUNTU --> UBUNTU_BUN
    UBUNTU --> UBUNTU_JDK
    UBUNTU_LLVM --> UBUNTU_LLVM_ZIG
    UBUNTU_LLVM_ZIG --> UBUNTU_LLVM_ZIG_RUST
    UBUNTU_PYTHON --> UBUNTU_PYTHON_UV_BUN
    UBUNTU_UV -.-> UBUNTU_PYTHON_UV_BUN
    UBUNTU_BUN -.-> UBUNTU_PYTHON_UV_BUN
    UBUNTU_JDK --> UBUNTU_JDK_MAVEN
```

</details>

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
| [`rtl8852bu_1.19.21-86-1_all.deb`](https://github.com/openhundun/artifact/releases/download/latest/rtl8852bu_1.19.21-86-1_all.deb) |      |

## schema

| name                                                                                                                                  | desc |
| ------------------------------------------------------------------------------------------------------------------------------------- | ---- |
| [`oh-my-pi/config.schema.json`](https://raw.githubusercontent.com/openhundun/artifact/main/source/schema/oh-my-pi/config.schema.json) |      |

## json

| name                                                                                                                  | desc |
| --------------------------------------------------------------------------------------------------------------------- | ---- |
| [`oh-my-pi/models.json`](https://raw.githubusercontent.com/openhundun/artifact/main/source/json/oh-my-pi/models.json) |      |
