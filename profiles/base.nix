{ pkgs, ... }:

let
  packages = import ../packages.nix { inherit pkgs; };
in
{
  imports = [
    ../modules/system/apps/astronvim.nix
    ../modules/system/nix/binary-cache.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment.systemPackages = packages.system;
}
