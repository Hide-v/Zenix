{ pkgs }:

{
  system = with pkgs; [
    vim
    git
    openssh
  ];

  user = with pkgs; [
    foot
    kitty
    gtk3 # 提供 gtk-launch，可直接启动默认浏览器的桌面入口。
    xdg-utils
  ];
}
