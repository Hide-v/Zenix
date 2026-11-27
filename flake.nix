{
  description = "zenix - NixOS and Home Manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    pi.url = "git+https://github.com/earendil-works/pi.git?ref=stable&shallow=1";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    magpie = {
      url = "git+https://github.com/yetone/magpie-releases.git?ref=main&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, magpie, pi, ... }: {
    nixosConfigurations = nixpkgs.lib.mapAttrs (
      hostname: hostModule:
      nixpkgs.lib.nixosSystem {
        specialArgs = { inherit home-manager; };
        modules = [
          ./profiles/base.nix
          hostModule
          {
            networking.hostName = nixpkgs.lib.mkDefault hostname;
            nixpkgs.overlays = [
              magpie.overlays.default
              (_final: prev: { pi = pi.packages.${prev.stdenv.hostPlatform.system}.pi; })
            ];
          }
        ];
      }
    ) (import ./hosts/index.nix);
  };
}
