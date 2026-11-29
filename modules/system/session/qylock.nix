{ pkgs, ... }:

{
  environment.systemPackages = [ (pkgs.callPackage ../../../pkgs/qylock.nix { }) ];
  security.pam.services.qylock = { };
}
