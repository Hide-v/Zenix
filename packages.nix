{ pkgs }:

{
  system = with pkgs; [
    vim
    git
    openssh
  ];

  user = [ ]; # Home Manager 用户软件包，例如 pkgs.btop。
}
