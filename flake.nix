{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    cachyos.url = "github:xddxdd/nix-cachyos-kernel/release";
    gnome-portal-permissions.url = "github:zetaloop/gnome-portal-permissions";

    pillow = {
      type = "pypi";
      package = "pillow";
      flake = false;
    };

    wanxiang = {
      url = "file+https://github.com/amzxyz/rime-wanxiang/releases/download/dict-nightly/rime-wanxiang-base.zip";
      flake = false;
    };

    wanxiang-grammar = {
      url = "file+https://github.com/amzxyz/rime-wanxiang-data/releases/download/LTS/wanxiang-lts-zh-hans.gram";
      flake = false;
    };

    ghostty = {
      url = "github:ghostty-org/ghostty/tip";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zetaloop = {
      url = "github:zetaloop/zetaloop";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      cachyos,
      ghostty,
      gnome-portal-permissions,
      home-manager,
      wanxiang,
      wanxiang-grammar,
      zetaloop,
      ...
    }:
    {
      nixosConfigurations.Delta = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit
            cachyos
            ghostty
            gnome-portal-permissions
            wanxiang
            wanxiang-grammar
            zetaloop
            ;
        };
        modules = [
          home-manager.nixosModules.home-manager
          zetaloop.nixosModules.pypi
          (
            { pkgs, ... }:
            {
              home-manager.extraSpecialArgs.pypi = zetaloop.lib.pypi self pkgs.python3_latest;
            }
          )
          ./hosts/delta
          ./desktop.nix
          ./edge.nix
        ];
      };
    };
}
