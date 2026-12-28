{
  lib,
  pkgs,
  cachyos,
  ghostty,
  gnome-portal-permissions,
  zetaloop,
  ...
}:
{
  imports = [
    ./hardware.nix
    ./waynergy.nix
    zetaloop.nixosModules.overcast
  ];

  system.stateVersion = "27.05";
  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [
    zetaloop.overlays.latest
    ghostty.overlays.default
    gnome-portal-permissions.overlays.default
    (_: prev: {
      ghostty = prev.ghostty.overrideAttrs (old: {
        zigBuildFlags = map (
          flag: if lib.hasPrefix "-Dcpu=" flag then "-Dcpu=raptorlake" else flag
        ) old.zigBuildFlags;
      });
    })
  ];
  networking.hostName = "Delta";
  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";

  boot = {
    loader.systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = cachyos.legacyPackages.x86_64-linux.linuxPackages-cachyos-latest-lto-x86_64-v3;
    tmp.cleanOnBoot = true;
  };

  zramSwap.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;

  services.power-profiles-daemon.enable = true;
  systemd.services.power-profiles-daemon = {
    wantedBy = [ "graphical.target" ];
    serviceConfig.ExecStartPost = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set performance";
  };

  services.scx-loader = {
    enable = true;
    config = {
      default_sched = "scx_lavd";
      default_mode = "LowLatency";
    };
  };

  # nsncd has no cache to flush. Restarting it during Wi-Fi setup interrupts mDNS lookups.
  networking.resolvconf.extraConfig = "libc_restart=:";

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
    };
  };

  services.openssh.enable = true;

  services.displayManager.autoLogin = {
    enable = true;
    user = "zetaloop";
  };

  systemd.user.units."org.gnome.Shell@user.service.d/virtual-monitor.conf" = {
    text = ''
      [Service]
      ExecStart=
      ExecStart=${pkgs.gnome-shell}/bin/gnome-shell --mode=%i --virtual-monitor 3072x1920@60
    '';
  };

  services.overcast.enable = true;
  networking.proxy = {
    default = "http://127.0.0.1:10808";
    noProxy = "localhost,127.0.0.1,::1,.local";
  };

  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [ "https://cache.lantian.pub/lantian" ];
      trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  users.users.zetaloop = {
    isNormalUser = true;
    description = "zetaloop";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };

  programs.git.enable = true;
  programs.zsh = {
    enable = true;
    promptInit = "PROMPT='%F{green}%n@%m%f %F{yellow}%~%f %# '";
  };
  programs.nix-ld.enable = true;

  home-manager = {
    useGlobalPkgs = true;
    extraSpecialArgs = { inherit zetaloop; };
    users.zetaloop = import ../../home.nix;
  };

  environment.systemPackages = with pkgs; [
    gh
    nixfmt
  ];
}
