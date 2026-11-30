{ pkgs, ... }:

{
  environment.systemPackages = [ (pkgs.callPackage ../../../pkgs/qylock.nix { }) ];
  security.pam.services.qylock = { };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "R1999_1";
    extraPackages = with pkgs.qt6; [
      qt5compat
      qtmultimedia
      qtsvg
    ];
  };
}
