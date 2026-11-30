{ pkgs }:

{
  system = with pkgs; [
    nix-output-monitor
    nvd
    vim
    neovim
    git
    openssh
    wget
    eza
    lazygit
    ripgrep
    fd
    fzf
    btop
    tree-sitter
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
    hypridle
    playerctl # Noctalia 歌词插件依赖。
    trash-cli
    localsend
  ];

  languages = with pkgs; {
    python = [
      python3
      uv
    ];

    cpp = [
      clang-tools
      cmake
      xmake
      gdb
    ];

    go = [
      go
      gopls
      golangci-lint
      gofumpt
      delve
    ];

    rust = [
      (lib.lowPrio rustup) # 同名命令优先使用下方独立安装的工具。
      rust-analyzer
      rustPlatform.rustLibSrc
      clippy
      rustfmt
    ];

    lua = [
      lua5_4
      lua54Packages.luarocks
      lua-language-server
      stylua
      selene
    ];
  };
}
