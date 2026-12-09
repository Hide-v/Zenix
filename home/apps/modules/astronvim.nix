{ lib, pkgs, ... }:

let
  # Keep the same toolchain as the system module so the installer can build
  # treesitter parsers and unpack the upstream AstroNvim repository.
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
    ${builtins.readFile ../../../modules/system/apps/astronvim.sh}
  '';
in
{
  home.packages = [ installer ];

  # This runs in the target user's systemd manager only. The previous system
  # level unit was instantiated for every user, including the SDDM greeter.
  systemd.user.services.astronvim-install = {
    Unit.Description = "Install or update the user's AstroNvim configuration";
    Service = {
      Type = "oneshot";
      ExecStart = lib.getExe' installer "astronvim-install";
      TimeoutStartSec = "20min";
    };
  };

  systemd.user.timers.astronvim-install = {
    Unit = {
      Description = "Bootstrap AstroNvim in the background on first login";
      ConditionPathExists = "!%S/astronvim/installed";
    };
    Timer.OnActiveSec = "30s";
    Install.WantedBy = [ "timers.target" ];
  };
}
