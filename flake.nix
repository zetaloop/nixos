{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    cachyos.url = "github:xddxdd/nix-cachyos-kernel/release";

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
      nixpkgs,
      cachyos,
      ghostty,
      home-manager,
      zetaloop,
      ...
    }:
    {
      nixosConfigurations.Delta = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit cachyos ghostty zetaloop; };
        modules = [
          home-manager.nixosModules.home-manager
          ./hosts/delta
          ./desktop.nix
          ./edge.nix
        ];
      };
    };
}
