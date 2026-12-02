{ pkgs, ... }:

let
  packages = import ../../packages.nix { inherit pkgs; };
in
{
  home.packages =
    packages.user
    ++ packages.nur
    ++ packages.unstable
    ++ builtins.concatLists (builtins.attrValues packages.languages);
}
