{
  pkgs,
  wanxiang,
  wanxiang-grammar,
  zetaloop,
  ...
}:
let
  cat-cursor = import ./cat-cursor.nix pkgs;

  # Deskflow needs libportal 0.10 or later for Wayland clipboard sharing.
  libportal = pkgs.libportal.overrideAttrs (prev: {
    version = "0.11.0";
    src = prev.src.override { sha256 = "sha256-9p1YniRgPxHGaV8hRwIyYaIrXDcXboq3kKHZ6xrJn70="; };
    patches = [ ]; # The Qt 6.9 fix is upstream.
  });

  rimeData = pkgs.runCommand "rime-wanxiang" { LANG = "C.UTF-8"; } ''
    data=$out/share/rime-data
    mkdir -p "$data"
    ${pkgs.libarchive}/bin/bsdtar -xf ${wanxiang} -C "$data"
    ln -s ${wanxiang-grammar} "$data/wanxiang-lts-zh-hans.gram"
    cp ${./wanxiang.custom.yaml} "$data/wanxiang.custom.yaml"

    # Rime compares the YAML timestamps embedded in each schema with the installed files.
    touch -r ${wanxiang} "$data"/*.yaml
    ${pkgs.librime}/bin/rime_deployer --build "$PWD" "$data" "$data/build"
  '';
in
{
  system.extraDependencies = [ cat-cursor.src ];

  system.replaceDependencies.replacements = [
    {
      oldDependency = pkgs.gtk4;
      newDependency = pkgs.gtk4.overrideAttrs (prev: {
        patches = (prev.patches or [ ]) ++ [ ./gtk4.patch ];
      });
    }
  ];

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.displayManager.gdm.autoSuspend = false;
  services.desktopManager.gnome.extraGSettingsOverridePackages = [ pkgs.gnome-settings-daemon ];
  services.desktopManager.gnome.extraGSettingsOverrides = ''
    [org.gnome.settings-daemon.plugins.power]
    sleep-inactive-ac-type='nothing'
  '';

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  i18n.inputMethod.ibus.engines = [
    (pkgs.ibus-engines.rime.override { rimeDataPkgs = [ rimeData ]; })
  ];

  fonts.packages = [ zetaloop.packages.${pkgs.stdenv.hostPlatform.system}.font-all ];

  programs.localsend.enable = true;

  systemd.services.rustdesk = {
    description = "RustDesk";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-user-sessions.service" ];
    requires = [ "network.target" ];
    path = [
      "/run/wrappers"
      "/run/current-system/sw"
    ];
    environment = {
      PULSE_LATENCY_MSEC = "60";
      PIPEWIRE_LATENCY = "1024/48000";
    };
    serviceConfig = {
      ExecStart = "${pkgs.rustdesk-flutter}/bin/rustdesk --service";
      LimitNOFILE = 100000;
      Restart = "on-failure";
    };
  };

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };

  environment.systemPackages = with pkgs; [
    cat-cursor
    ((deskflow.override { inherit libportal; }).overrideAttrs (prev: {
      patches = (prev.patches or [ ]) ++ [ ./deskflow.patch ];
    }))
    desktop-file-utils
    gnomeExtensions.appindicator
    libnotify
    libreoffice
    libsecret
    rustdesk-flutter
    siyuan
    vscode
    wl-clipboard
    xpipe
    zenity
  ];
}
