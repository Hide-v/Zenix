{ pkgs, ... }:

let
  packages = import ../packages.nix { inherit pkgs; };
in
{
  imports = [ ../modules/system/nix/binary-cache.nix ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment.systemPackages = packages.system;
}
