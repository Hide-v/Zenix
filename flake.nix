{
  description = "zenix - NixOS and Home Manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-cachyos-kernel.url = "git+https://github.com/xddxdd/nix-cachyos-kernel?ref=release&shallow=1";
    bennu.url = "github:nsjsv/Bennu/stable";
    pi.url = "git+https://github.com/earendil-works/pi.git?ref=stable&shallow=1";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    magpie = {
      url = "git+https://github.com/yetone/magpie-releases.git?ref=main&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      nix-cachyos-kernel,
      bennu,
      home-manager,
      magpie,
      pi,
      nur,
      rust-overlay,
      ...
    }:
    {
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
                nur.overlays.default
                rust-overlay.overlays.default
                nix-cachyos-kernel.overlays.pinned
                # Bennu 用它自己 pin 的 nixpkgs，别加 inputs.nixpkgs.follows，
                # 否则拿不到 bennu.cachix.org 里按上游修订构建的缓存。
                (_final: prev: {
                  bennu = bennu.packages.${prev.stdenv.hostPlatform.system}.default;
                })
                (_final: prev: { pi = pi.packages.${prev.stdenv.hostPlatform.system}.pi; })
                (final: prev: {
                  unstable = import nixpkgs-unstable {
                    inherit (final) config;
                    inherit (final.stdenv.hostPlatform) system;
                  };
                })
              ];
            }
          ];
        }
      ) (import ./hosts/index.nix);
    };
}
