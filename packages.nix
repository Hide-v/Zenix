{ pkgs }:

{
  system = with pkgs; [
    vim
    neovim
    git
    openssh
    eza
    lazygit
  ];

  user = with pkgs; [
    kitty
    gtk3 # 提供 gtk-launch，可直接启动默认浏览器的桌面入口。
    xdg-utils
    neovide
    helix
    vscode
    fastfetch
    starship
    zoxide
    github-copilot-cli
    maple-mono.NF-CN
    google-chrome
    pi
    magpie
    noctalia
  ];
}
