{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    cachyos.url = "github:xddxdd/nix-cachyos-kernel/release";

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
      nixpkgs,
      cachyos,
      home-manager,
      zetaloop,
      ...
    }:
    {
      nixosConfigurations.Delta = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit cachyos zetaloop; };
        modules = [
          home-manager.nixosModules.home-manager
          ./hosts/delta
          ./desktop.nix
          ./edge.nix
        ];
      };
    };
}
