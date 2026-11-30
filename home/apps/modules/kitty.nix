{ pkgs, ... }:

{
  xdg.configFile = {
    "kitty/kitty.conf".source = ../kitty/kitty.conf;
    "kitty/themes/zenix-default.conf".source = ../kitty/themes/noctalia.conf;
    "kitty/kitty.sh".source = pkgs.writeShellScript "kitty.sh" (builtins.readFile ../kitty/kitty.sh);
  };
}
