# image

## OS

| `nix:2`           | `alpine:3`                | `debian:13`                   | `ubuntu:24`                   | desc |
| ----------------- | ------------------------- | ----------------------------- | ----------------------------- | ---- |
| `bashInteractive` | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `bzip2`           | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `cacert`          | `apk add ca-certificates` | `apt install ca-certificates` | `apt install ca-certificates` |      |
| `coreutils`       | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `curl`            | `apk add curl`            | `apt install curl`            | `apt install curl`            |      |
| `file`            | `apk add file`            | `apt install file`            | `apt install file`            |      |
| `findutils`       | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `gawk`            | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `git`             | `apk add git`             | `apt install git`             | `apt install git`             |      |
| `gnugrep`         | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `gnused`          | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `gnutar`          | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `gzip`            | `(BUILTIN)`               | `(BUILTIN)`                   | `(BUILTIN)`                   |      |
| `iproute2`        | `apk add iproute2`        | `apt install iproute2`        | `apt install iproute2`        |      |
| `iputils`         | `apk add iputils`         | `apt install iputils-ping`    | `apt install iputils-ping`    |      |
| `jq`              | `apk add jq`              | `apt install jq`              | `apt install jq`              |      |
| `libgcc`          | `apk add libstdc++`       | `apt install libstdc++6`      | `apt install libstdc++6`      |      |
| `lsof`            | `apk add lsof`            | `apt install lsof`            | `apt install lsof`            |      |
| `netcat-openbsd`  | `apk add netcat-openbsd`  | `apt install netcat-openbsd`  | `apt install netcat-openbsd`  |      |
| `openssl`         | `apk add openssl`         | `apt install openssl`         | `apt install openssl`         |      |
| `patch`           | `apk add patch`           | `apt install patch`           | `apt install patch`           |      |
| `procps`          | `apk add procps-ng`       | `apt install procps`          | `apt install procps`          |      |
| `tzdata`          | `apk add tzdata`          | `apt install tzdata`          | `apt install tzdata`          |      |
| `unzip`           | `apk add unzip`           | `apt install unzip`           | `apt install unzip`           |      |
| `xz`              | `apk add xz`              | `apt install xz-utils`        | `apt install xz-utils`        |      |
| `zip`             | `apk add zip`             | `apt install zip`             | `apt install zip`             |      |

## Toolchain

| toolchain | `nix:2`                                                           | `alpine:3`                                                                                                                                         | `debian:13` | `ubuntu:24`                                                                                                                                     | desc |
| --------- | ----------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- | ----------------------------------------------------------------------------------------------------------------------------------------------- | ---- |
| `llvm`    |                                                                   | `ccache`<br/>`(clang21\|clang22)`<br/>`(llvm21\|llvm22)`<br/>`cmake`<br/>`gcc`<br/>`make`<br/>`mold`<br/>`ninja-build`<br/>`pkgconf`<br/>`sccache` |             | `ccache`<br/>`(clang-21\|clang-22)`<br/>`(llvm-21\|llvm-22)`<br/>`cmake`<br/>`make`<br/>`mold`<br/>`ninja-build`<br/>`pkg-config`<br/>`sccache` |      |
| `zig`     |                                                                   | `zig`                                                                                                                                              |             | `(ZIP)`                                                                                                                                         |      |
| `rust`    |                                                                   | `rustup`                                                                                                                                           |             | `COPY --from=docker.io/rust`                                                                                                                    |      |
| `go`      | `go_1_27`                                                         |                                                                                                                                                    |             | `COPY --from=docker.io/library/golang`                                                                                                          |      |
| `python`  | `(python313\|python314)`                                          |                                                                                                                                                    |             | `(ZIP)`                                                                                                                                         |      |
| `uv`      | `uv`                                                              |                                                                                                                                                    |             | `COPY --from=ghcr.io/astral-sh/uv`                                                                                                              |      |
| `bun`     | `bun`                                                             |                                                                                                                                                    |             | `COPY --from=docker.io/oven/bun`                                                                                                                |      |
| `jdk`     | `(jdk8_headless\|jdk17_headless\|jdk21_headless\|jdk25_headless)` |                                                                                                                                                    |             | `COPY --from=docker.io/library/eclipse-temurin`                                                                                                 |      |
| `maven`   | `maven`                                                           |                                                                                                                                                    |             | `COPY --from=docker.io/library/maven`                                                                                                           |      |
