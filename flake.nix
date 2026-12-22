{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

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
      home-manager,
      zetaloop,
      ...
    }:
    {
      nixosConfigurations.Delta = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit zetaloop; };
        modules = [
          home-manager.nixosModules.home-manager
          ./hosts/delta
          ./desktop.nix
          ./edge.nix
        ];
      };
    };
}
