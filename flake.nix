{
  description = "zenix - NixOS and Home Manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-cachyos-kernel.url = "git+https://github.com/xddxdd/nix-cachyos-kernel?ref=release&shallow=1";
    luciole.url = "git+https://github.com/noctalia-dev/luciole?ref=cachix&shallow=1";
    noctalia.url = "git+https://github.com/noctalia-dev/noctalia?ref=cachix&shallow=1";
    umbriel.url = "git+https://github.com/noctalia-dev/umbriel?ref=cachix&shallow=1";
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
      luciole,
      noctalia,
      umbriel,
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
          specialArgs = { inherit home-manager luciole; };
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
                # Noctalia 用官方 flake 的产物覆盖 nixpkgs 里的版本，
                # `cachix` 分支保证跟踪的是 CI 已缓存的提交。
                (_final: prev: {
                  noctalia = noctalia.packages.${prev.stdenv.hostPlatform.system}.default;
                  umbriel = umbriel.packages.${prev.stdenv.hostPlatform.system}.default;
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
