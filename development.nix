{
  config,
  pkgs,
  pypi,
  zetaloop,
  ...
}:
let
  tools = zetaloop.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.cargo/bin"
    "${config.home.homeDirectory}/go/bin"
  ];

  home.sessionSearchVariables.PKG_CONFIG_PATH =
    with pkgs;
    map (pkg: "${lib.getDev pkg}/lib/pkgconfig") (
      lib.closePropagation [
        fontconfig
        openssl
      ]
    );

  programs.pnpm = {
    enable = true;
    package = tools.pnpm;
  };
  programs.java = {
    enable = true;
    package = pkgs.jdk_latest;
  };

  home.packages = with pkgs; [
    (lib.hiPrio gcc)
    llvmPackages_latest.clang
    llvmPackages_latest.clang-tools
    llvmPackages_latest.llvm
    llvmPackages_latest.lld
    llvmPackages_latest.lldb
    gdb
    nasm
    cmake
    gnumake
    ninja
    openssl
    pkg-config
    protobuf
    sccache

    rustup
    nodejs_latest
    bun
    deno
    (python3_latest.withPackages (ps: [
      pypi.pillow
      ps.tkinter
    ]))
    python-launcher
    uv
    ruff
    ty
    go
    gogup
    golangci-lint
    (maven.override { jdk_headless = config.programs.java.package; })
    (dotnetCorePackages.combinePackages [
      dotnet-sdk_latest
      dotnet-runtime_10
    ])
    zig
    ruby_latest
    lua

    actionlint
    nixd
    shellcheck

    tools.codex

    android-tools
    apktool
    jadx
    tools.avdroot
    tools.ddc
    tools.jcdc

    capa
    flare-floss
    ipsw
    rizin
    wabt
    tools.cpp2il
    tools.dae
    tools.detect-it-easy
    tools.dj
    tools.ilspycmd
    tools.jd
    tools.pycdc
    tools.udf
  ];
}
