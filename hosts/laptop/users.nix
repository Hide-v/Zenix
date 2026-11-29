{ pkgs, ... }:

{
  programs.fish.enable = true;

  users.users.sweet = {
    isNormalUser = true;
    description = "sweet";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.fish;
  };

  home-manager.users.sweet.imports = [
    ../../home/users/sweet.nix
    ../../home/apps/modules/hyprland.nix
  ];
}
