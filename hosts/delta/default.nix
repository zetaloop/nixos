{ pkgs, ... }:
{
  imports = [
    ./hardware.nix
  ];

  system.stateVersion = "27.05";
  nixpkgs.config.allowUnfree = true;
  networking.hostName = "Delta";
  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";

  boot = {
    loader.systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = pkgs.linuxPackages_latest;
    tmp.cleanOnBoot = true;
  };

  zramSwap.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
    };
  };

  services.openssh.enable = true;

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    optimise.automatic = true;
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
    users.zetaloop = import ../../home.nix;
  };

  environment.systemPackages = with pkgs; [
    gh
    nixfmt
  ];
}
