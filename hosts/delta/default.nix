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
  };

  programs.git.enable = true;
  environment.systemPackages = with pkgs; [
    gh
    nixfmt
  ];
}
