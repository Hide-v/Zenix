{ pkgs, ... }:

{
  environment.systemPackages = [ (pkgs.callPackage ../../../pkgs/qylock.nix { }) ];
  security.pam.services.qylock = { };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "R1999_1";

    # Weston needs to load Mesa and its GL renderer from the HDD on a cold boot.
    # The stock 15 second socket timeout is just short enough to fail the first
    # greeter (and show the password prompt twice). Give it more headroom while
    # the boot-time I/O work settles.
    package = pkgs.kdePackages.sddm.override {
      sddm-unwrapped = pkgs.kdePackages.sddm-unwrapped.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/helper/waylandsocketwatcher.cpp \
            --replace-fail "m_timer.setInterval(15000);" "m_timer.setInterval(30000);"
        '';
      });
    };
    extraPackages = with pkgs.qt6; [
      qt5compat
      qtmultimedia
      qtsvg
    ];
  };
}
