# image

## OS

| `nix:2`           | `alpine:3`        | `debian:13`       | `ubuntu:24`       |
| ----------------- | ----------------- | ----------------- | ----------------- |
| `bashInteractive` | (自带)            | (自带)            | (自带)            |
| `bzip2`           | (自带)            | (自带)            | (自带)            |
| `cacert`          | `ca-certificates` | `ca-certificates` | `ca-certificates` |
| `coreutils`       | (自带)            | (自带)            | (自带)            |
| `curl`            | `curl`            | `curl`            | `curl`            |
| `file`            | `file`            | `file`            | `file`            |
| `findutils`       | (自带)            | (自带)            | (自带)            |
| `gawk`            | (自带)            | (自带)            | (自带)            |
| `git`             | (暂无)            | (暂无)            | (暂无)            |
| `gnugrep`         | (自带)            | (自带)            | (自带)            |
| `gnused`          | (自带)            | (自带)            | (自带)            |
| `gnutar`          | (自带)            | (自带)            | (自带)            |
| `gzip`            | (自带)            | (自带)            | (自带)            |
| `iproute2`        | `iproute2`        | `iproute2`        | `iproute2`        |
| `iputils`         | `iputils`         | `iputils-ping`    | `iputils-ping`    |
| `jq`              | `jq`              | `jq`              | `jq`              |
| `libgcc`          | `libstdc++`       | `libstdc++6`      | `libstdc++6`      |
| `lsof`            | `lsof`            | `lsof`            | `lsof`            |
| `netcat-openbsd`  | `netcat-openbsd`  | `netcat-openbsd`  | `netcat-openbsd`  |
| `openssl`         | `openssl`         | `openssl`         | `openssl`         |
| `patch`           | `patch`           | `patch`           | `patch`           |
| `procps`          | `procps-ng`       | `procps`          | `procps`          |
| `tzdata`          | `tzdata`          | `tzdata`          | `tzdata`          |
| `unzip`           | `unzip`           | `unzip`           | `unzip`           |
| `xz`              | `xz`              | `xz-utils`        | `xz-utils`        |
| `zip`             | `zip`             | `zip`             | `zip`             |

## Toolchain

| toolchain | `nix:2`                                                                  | `alpine:3`                                                                                                                                             | `debian:13` | `ubuntu:24`                                                                                                                                             |
| --------- | ------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `llvm`    | (暂无)                                                                   | `ccache` + `clang21` + `lld21` + `llvm21` / `clang22` + `lld22` + `llvm22` + `cmake` + `gcc` + `make` + `mold` + `ninja-build` + `pkgconf` + `sccache` | (暂无)      | `ccache` + `clang-21` + `lld-21` + `llvm-21` / `clang-22` + `lld-22` + `llvm-22` + `cmake` + `make` + `mold` + `ninja-build` + `pkg-config` + `sccache` |
| `zig`     | (暂无)                                                                   | `zig`                                                                                                                                                  | (暂无)      | (ZIP)                                                                                                                                                   |
| `rust`    | (暂无)                                                                   | `rustup`                                                                                                                                               | (暂无)      | `COPY --from=docker.io/rust`                                                                                                                            |
| `go`      | `go_1_27`                                                                | (暂无)                                                                                                                                                 | (暂无)      | `COPY --from=docker.io/library/golang`                                                                                                                  |
| `python`  | `python313` / `python314`                                                | (暂无)                                                                                                                                                 | (暂无)      | (ZIP)                                                                                                                                                   |
| `uv`      | `uv`                                                                     | (暂无)                                                                                                                                                 | (暂无)      | `COPY --from=ghcr.io/astral-sh/uv`                                                                                                                      |
| `bun`     | `bun`                                                                    | (暂无)                                                                                                                                                 | (暂无)      | `COPY --from=docker.io/oven/bun`                                                                                                                        |
| `jdk`     | `jdk8_headless` / `jdk17_headless` / `jdk21_headless` / `jdk25_headless` | (暂无)                                                                                                                                                 | (暂无)      | `COPY --from=docker.io/library/eclipse-temurin`                                                                                                         |
| `maven`   | `maven`                                                                  | (暂无)                                                                                                                                                 | (暂无)      | `COPY --from=docker.io/library/maven`                                                                                                                   |
