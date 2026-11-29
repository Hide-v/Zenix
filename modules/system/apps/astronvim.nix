{ lib, pkgs, ... }:

let
  # AstroNvim uses these tools to build parsers and install plugins on NixOS.
  runtimeTools = with pkgs; [ gcc gnumake tree-sitter unzip ];
  installer = pkgs.writeShellScriptBin "astronvim-install" ''
    export PATH=${lib.makeBinPath (runtimeTools ++ (with pkgs; [
      neovim
      coreutils
      curl
      git
      gnutar
      gzip
      util-linux
    ]))}:"$PATH"
    ${builtins.readFile ./astronvim.sh}
  '';
in
{
  environment.systemPackages = runtimeTools ++ [ installer ];

  systemd.user.services.astronvim-install = {
    description = "Install or update the user's AstroNvim configuration";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = lib.getExe' installer "astronvim-install";
      TimeoutStartSec = "20min";
    };
  };

  systemd.user.timers.astronvim-install = {
    description = "Bootstrap AstroNvim in the background on first login";
    wantedBy = [ "timers.target" ];
    unitConfig.ConditionPathExists = "!%S/astronvim/installed";
    timerConfig.OnActiveSec = "5s";
  };
}
