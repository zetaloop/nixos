{ pkgs, ... }:
let
  root = {
    device = "/dev/disk/by-partlabel/root";
    fsType = "btrfs";
  };
in
{
  nixpkgs.hostPlatform = "x86_64-linux";

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-intel" ];

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];

  services.btrfs.autoScrub.enable = true;

  fileSystems = {
    "/" = root // {
      options = [ "compress=zstd:1" ];
    };
    "/home" = root // {
      options = [ "subvol=home" ];
    };
    "/nix" = root // {
      options = [ "subvol=nix" ];
    };
    "/boot" = {
      device = "/dev/disk/by-partlabel/EFI";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };
}
