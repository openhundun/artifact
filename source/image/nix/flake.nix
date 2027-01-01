{
    description = "nix based image";

    inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    outputs = {nixpkgs, ...}: let
        systemList = ["x86_64-linux" "aarch64-linux"];

        mkImageSet = pkgs: let
            inherit (pkgs) lib;

            patchPipVendor = pkgs.writeText "patch-pip-vendor.py" ''
                import json
                import re
                from pathlib import Path
                VERSIONS = {"setuptools": "84.2.1"}
                def pin_requirement(line: str) -> str:
                    name = line.split("==", 1)[0].strip()
                    return f"{name}=={VERSIONS[name]}" if name in VERSIONS else line
                def pin_reference(match: re.Match[str]) -> str:
                    name = match.group(1)
                    return f"pkg:pypi/{name}@{VERSIONS[name]}" if name in VERSIONS else match.group(0)
                def pin_component(component: dict[str, str]) -> dict[str, str]:
                    version = VERSIONS.get(component.get("name", ""))
                    return {**component, "version": version} if version else component
                def main() -> None:
                    vendor = Path("src/pip/_vendor/vendor.txt")
                    bom = Path("src/pip/_vendor/bom.cdx.json")
                    vendor.write_text("\n".join(map(pin_requirement, vendor.read_text().splitlines())) + "\n")
                    data = json.loads(re.sub(r'pkg:pypi/([^@"]+)@[^"]*', pin_reference, bom.read_text()))
                    bom.write_text(json.dumps({**data, "components": list(map(pin_component, data.get("components", [])))}, indent=2) + "\n")
                if __name__ == "__main__":
                    main()
            '';

            mkPython = python:
                python.override {
                    packageOverrides = _pyFinal: pyPrev: {
                        pip = pyPrev.pip.overrideAttrs (old: {
                            version = "26.3";
                            src = pkgs.fetchFromGitHub {owner = "pypa"; repo = "pip"; tag = "26.3"; hash = "sha256-YOlROMhhUTM1CoiHh7NbWnHSe/fPhNylLpiOorzzVDs=";};
                            postPatch = (old.postPatch or "") + "\n${pkgs.python3.interpreter} ${patchPipVendor}\n";
                        });
                    };
                };

            baseEnv = {
                PATH = "/bin";
                HOME = "/root";
                TZ = "Asia/Shanghai";
                TIME_STYLE = "+%Y-%m-%d %H:%M:%S";
                SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
                NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
            };

            nixConf = pkgs.writeText "nix.conf" ''
                substituters = https://mirrors.cernet.edu.cn/nix-channels/store
                sandbox = false
                filter-syscalls = false
                experimental-features = nix-command flakes
            '';

            baseScript = ''
                mkdir -m 1777 -p tmp
                mkdir -p etc/nix etc/ssl/certs root usr/share
                printf "%s\n" "root:x:0:0:root:/root:/bin/bash" > etc/passwd
                printf "%s\n" "root:x:0:" > etc/group
                ln -s ${nixConf} etc/nix/nix.conf
                ln -s ${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt etc/ssl/certs/ca-bundle.crt
                ln -s ${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt etc/ssl/certs/ca-certificates.crt
                ln -s ${pkgs.tzdata}/share/zoneinfo usr/share/zoneinfo
            '';

            nixEnv = {};

            pythonEnv = {
                PIP_DISABLE_PIP_VERSION_CHECK = "1";
                PIP_INDEX_URL = "https://mirrors.cernet.edu.cn/pypi/web/simple";
                PIP_TRUSTED_HOST = "";
                PYTHONFAULTHANDLER = "1";
                PYTHONDONTWRITEBYTECODE = "1";
            };

            jdkEnv = {
                JAVA_HOME = "/opt/jdk";
                JDK_JAVA_OPTIONS = "--add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.lang.invoke=ALL-UNNAMED --add-opens=java.base/java.lang.reflect=ALL-UNNAMED --add-opens=java.base/java.io=ALL-UNNAMED --add-opens=java.base/java.net=ALL-UNNAMED --add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/java.util=ALL-UNNAMED --add-opens=java.base/java.util.concurrent=ALL-UNNAMED --add-opens=java.base/java.util.concurrent.atomic=ALL-UNNAMED --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED --add-opens=java.base/sun.nio.ch=ALL-UNNAMED --add-opens=java.base/sun.nio.cs=ALL-UNNAMED --add-opens=java.base/sun.security.action=ALL-UNNAMED --add-opens=java.base/sun.util.calendar=ALL-UNNAMED --add-opens=java.security.jgss/sun.security.krb5=ALL-UNNAMED";
                PATH = "/opt/jdk/bin:/bin";
            };

            goEnv = {
                CGO_ENABLED = "0";
                GO111MODULE = "on";
                GOPROXY = "https://goproxy.cn,direct";
                GOROOT = "${pkgs.go_1_27}/share/go";
                GOTOOLCHAIN = "local";
            };

            uvEnv = {
                UV_DEFAULT_INDEX = "https://mirrors.cernet.edu.cn/pypi/web/simple";
                UV_INSECURE_HOST = "";
                UV_PYTHON_INSTALL_MIRROR = "https://registry.npmmirror.com/-/binary/python-build-standalone";
            };

            bunfig = pkgs.writeText "bunfig.toml" ''
                [install]
                linker   = "hoisted"
                lockfile = { save = false }
                registry = { url = "https://registry.npmmirror.com" }
            '';

            bunEnv = {
                BUN_INSTALL = "/opt/bun";
                NPM_CONFIG_REGISTRY = "https://registry.npmmirror.com";
                PATH = "/opt/bun/bin:/opt/bun/node-fallback-bin:/bin";
            };

            mavenSettings = pkgs.writeText "settings.xml" ''
                <?xml version="1.0" encoding="UTF-8" ?>
                <settings>
                    <mirrors>
                        <mirror>
                            <id>mirror-public</id>
                            <mirrorOf>*</mirrorOf>
                            <url>https://maven.aliyun.com/repository/public</url>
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
            '';

            specList = [
                {name = "bashInteractive"; version = "latest"; pkg = pkgs.bashInteractive; base = true;}
                {name = "bzip2"; version = "latest"; pkg = pkgs.bzip2; base = true;}
                {name = "cacert"; version = "latest"; pkg = pkgs.cacert; base = true;}
                {name = "coreutils"; version = "latest"; pkg = pkgs.coreutils; base = true;}
                {name = "curl"; version = "latest"; pkg = pkgs.curl; base = true;}
                {name = "file"; version = "latest"; pkg = pkgs.file; base = true;}
                {name = "findutils"; version = "latest"; pkg = pkgs.findutils; base = true;}
                {name = "gawk"; version = "latest"; pkg = pkgs.gawk; base = true;}
                {name = "git"; version = "latest"; pkg = pkgs.git; base = true;}
                {name = "gnugrep"; version = "latest"; pkg = pkgs.gnugrep; base = true;}
                {name = "gnused"; version = "latest"; pkg = pkgs.gnused; base = true;}
                {name = "gnutar"; version = "latest"; pkg = pkgs.gnutar; base = true;}
                {name = "gzip"; version = "latest"; pkg = pkgs.gzip; base = true;}
                {name = "iproute2"; version = "latest"; pkg = pkgs.iproute2; base = true;}
                {name = "iputils"; version = "latest"; pkg = pkgs.iputils; base = true;}
                {name = "jq"; version = "latest"; pkg = pkgs.jq; base = true;}
                {name = "libstdc++"; version = "latest"; pkg = pkgs.libgcc; base = true;}
                {name = "lsof"; version = "latest"; pkg = pkgs.lsof; base = true;}
                {name = "netcat-openbsd"; version = "latest"; pkg = pkgs.netcat-openbsd; base = true;}
                {name = "openssl"; version = "latest"; pkg = pkgs.openssl; base = true;}
                {name = "patch"; version = "latest"; pkg = pkgs.patch; base = true;}
                {name = "procps"; version = "latest"; pkg = pkgs.procps; base = true;}
                {name = "tzdata"; version = "latest"; pkg = pkgs.tzdata; base = true;}
                {name = "unzip"; version = "latest"; pkg = pkgs.unzip; base = true;}
                {name = "xz"; version = "latest"; pkg = pkgs.xz; base = true;}
                {name = "zip"; version = "latest"; pkg = pkgs.zip; base = true;}
                {name = "nix"; version = "2"; pkg = pkgs.nixVersions.latest; env = nixEnv;}
                {name = "python"; version = "3.13"; pkg = (mkPython pkgs.python313).withPackages (ps: [ps.pip ps.setuptools]); env = pythonEnv;}
                {name = "python"; version = "3.14"; pkg = (mkPython pkgs.python314).withPackages (ps: [ps.pip ps.setuptools]); env = pythonEnv;}
                {name = "jdk"; version = "8"; pkg = pkgs.jdk8_headless; env = jdkEnv; script = "mkdir -p opt\nln -s ${pkgs.jdk8_headless.home} opt/jdk\n";}
                {name = "jdk"; version = "17"; pkg = pkgs.jdk17_headless; env = jdkEnv; script = "mkdir -p opt\nln -s ${pkgs.jdk17_headless.home} opt/jdk\n";}
                {name = "jdk"; version = "21"; pkg = pkgs.jdk21_headless; env = jdkEnv; script = "mkdir -p opt\nln -s ${pkgs.jdk21_headless.home} opt/jdk\n";}
                {name = "jdk"; version = "25"; pkg = pkgs.jdk25_headless; env = jdkEnv; script = "mkdir -p opt\nln -s ${pkgs.jdk25_headless.home} opt/jdk\n";}
                {name = "maven"; version = "3"; pkgList = []; script = "mkdir -p root/.m2\ninstall -m 644 ${mavenSettings} root/.m2/settings.xml\n";}
                {name = "go"; version = "1.27"; pkg = pkgs.go_1_27; env = goEnv;}
                {name = "uv"; version = "latest"; pkg = pkgs.uv; env = uvEnv;}
                {name = "bun"; version = "latest"; pkg = pkgs.bun; env = bunEnv; script = "mkdir -p opt/bun/bin opt/bun/node-fallback-bin root\nln -s ${pkgs.bun}/bin/bun opt/bun/bin/bun\nln -s ${pkgs.bun}/bin/bun opt/bun/bin/bunx\nln -s ${pkgs.bun}/bin/bun opt/bun/node-fallback-bin/node\ninstall -m 644 ${bunfig} root/.bunfig.toml\n";}
            ];

            stackList = [
                ["nix"]
                ["nix" "go"]
                ["nix" "python"]
                ["nix" "uv"]
                ["nix" "bun"]
                ["nix" "jdk"]
                ["nix" "python" "uv"]
                ["nix" "uv" "bun"]
                ["nix" "jdk" "maven"]
                ["nix" "python" "uv" "bun"]
            ];

            normalize = spec: spec // {env = spec.env or {}; pkgList = spec.pkgList or [spec.pkg]; script = spec.script or "";};

            specByName = name: lib.map normalize (lib.filter (spec: spec.name == name) specList);

            mkImage = {
                name,
                tag,
                pkgList,
                env ? {},
                script ? "",
            }: {
                inherit name tag;
                drv = pkgs.dockerTools.buildLayeredImage {
                    inherit name tag;
                    contents = pkgs.buildEnv {
                        name = "${name}-root";
                        paths = (lib.map (spec: spec.pkg) (lib.filter (spec: spec.base or false) specList)) ++ pkgList;
                        pathsToLink = ["/bin"];
                    };
                    extraCommands = baseScript + script;
                    config = {
                        Env = lib.mapAttrsToList (key: value: "${key}=${value}") (baseEnv // env);
                        Cmd = ["/bin/bash"];
                        Labels = {"org.opencontainers.image.source" = "https://github.com/openhundun/artifact";};
                    };
                };
            };

            mkFamily = stack:
                lib.map (
                    combo: let
                        maven = pkgs.maven.override {jdk_headless = combo.jdk.pkg;};
                    in
                        mkImage {
                            name = lib.concatStringsSep "-" stack;
                            tag = lib.concatStringsSep "-" (lib.map (name: combo.${name}.version) stack);
                            pkgList = lib.concatMap (name: combo.${name}.pkgList) stack ++ lib.optionals (combo ? maven) [maven];
                            env = lib.foldl' (acc: name: acc // combo.${name}.env) {} stack // lib.optionalAttrs (combo ? maven) {MAVEN_HOME = "${maven}/maven";};
                            script = lib.concatMapStrings (name: combo.${name}.script) stack;
                        }
                ) (lib.cartesianProduct (lib.genAttrs stack specByName));

            imageList = lib.concatMap mkFamily stackList;
        in
            lib.listToAttrs (lib.map (image: lib.nameValuePair "${image.name}:${image.tag}" image.drv) imageList);
    in {
        packages = nixpkgs.lib.genAttrs systemList (system: mkImageSet nixpkgs.legacyPackages.${system});
    };
}
