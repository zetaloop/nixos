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
