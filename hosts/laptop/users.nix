{ pkgs, ... }:

{
  programs.fish.enable = true;

  users.users.sweet = {
    isNormalUser = true;
    description = "sweet";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.fish;
  };

  home-manager.users.sweet = import ../../home/users/sweet.nix;
}
