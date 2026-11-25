{ pkgs, ... }:

let
  packages = import ../../packages.nix { inherit pkgs; };
in
{
  home.packages = packages.user;
}
