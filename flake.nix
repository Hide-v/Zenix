{
  description = "zenix - NixOS and Home Manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }: {
    nixosConfigurations = nixpkgs.lib.mapAttrs (
      hostname: hostModule:
      nixpkgs.lib.nixosSystem {
        specialArgs = { inherit home-manager; };
        modules = [
          ./profiles/base.nix
          hostModule
          { networking.hostName = nixpkgs.lib.mkDefault hostname; }
        ];
      }
    ) (import ./hosts/index.nix);
  };
}
