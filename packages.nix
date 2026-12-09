{ pkgs }:

{
  # 全机安装的 CLI 工具，接到 environment.systemPackages。
  system = with pkgs; [
    # === 编辑器与 IDE (Editors) ===
    neovim
    vim

    # === 光标主题 (Cursor Themes) ===
    bibata-cursors

    # === 开发与构建工具 (Development & Build Tools) ===
    git
    lazygit
    tree-sitter

    # === 文件管理 (File Managers) ===
    eza
    yazi

    # === 网络与远程访问 (Network & Remote) ===
    openssh
    wget

    # === 系统与硬件监控 (System & Hardware) ===
    btop

    # === Nix 辅助工具 (Nix Tooling) ===
    nix-output-monitor
    nvd
  ];

  # 通过 Home Manager 安装的用户应用，接到 home.packages。
  user = with pkgs; [
    # === 编辑器与 IDE (Editors) ===
    helix
    neovide
    vscode

    # === 终端与 Shell 工具 (Terminal & Shell) ===
    fastfetch
    kitty
    starship
    zoxide

    # === 文件与文本搜索 (Files & Search) ===
    # fish 的 fzf 补全与 Ctrl+F / Ctrl+G 依赖这四个命令，必须随用户环境安装。
    bat
    fd
    fzf
    ripgrep

    # === 文件管理器与预览 (File Manager & Previews) ===
    bennu # GUI 文件管理器，Super+E 唤出；overlay 来自 flake 的 bennu input。
    ffmpeg # Bennu 的音视频预览。
    ffmpegthumbnailer # Bennu 的视频缩略图。
    poppler-utils # Bennu 的 PDF 预览。
    _7zz # Bennu 的 zip/7z/rar 预览与解压。

    # === 开发与构建工具 (Development & Build Tools) ===
    github-copilot-cli

    # === Git 凭据与 GPG (Git Credentials & GPG) ===
    git-credential-manager
    pass
    pinentry-qt

    # === 网络与桌面集成 (Network & Desktop Integration) ===
    google-chrome
    gtk3 # 提供 gtk-launch，可直接启动默认浏览器的桌面入口。
    localsend
    xdg-utils

    # === 桌面环境与窗口管理 (Desktop & Window Management) ===
    hypridle
    magpie
    noctalia
    pi

    # === 多媒体与字体 (Multimedia & Fonts) ===
    maple-mono.NF-CN
    playerctl # Noctalia 歌词插件依赖。

    # === 系统工具 (System Utilities) ===
    trash-cli
  ];

  # NUR 中的包，附带构建所需的 Rust 工具链覆盖。
  nur =
    let
      rustToolchain = pkgs.rust-bin.stable.latest.default;
      rustPlatform = pkgs.makeRustPlatform {
        rustc = rustToolchain;
        cargo = rustToolchain;
      };
    in
    with pkgs; [
      (nur.repos.mio.elyoffice.override { inherit rustPlatform; })
    ];

  # 仅 unstable 分支提供的包。
  unstable = with pkgs.unstable; [
    # 微信在 Wayland 下点击偏移、截图异常，强制以 XWayland 客户端运行。
    (wechat.overrideAttrs (old: {
      preFixup = (old.preFixup or "") + ''
        wrapProgram "$out/bin/wechat" --set QT_QPA_PLATFORM xcb
      '';
    }))
  ];

  # 各语言的开发工具链，按语言分组。
  languages = with pkgs; {
    # === Python ===
    python = [
      python3
      uv
    ];

    # === C/C++ ===
    cpp = [
      clang-tools
      cmake
      gdb
      xmake
    ];

    # === Go ===
    go = [
      delve
      go
      gofumpt
      golangci-lint
      gopls
    ];

    # === Rust ===
    rust = [
      (rust-bin.stable.latest.default.override {
        extensions = [ "rust-src" ];
      })
      rust-analyzer
    ];

    # === Lua ===
    lua = [
      lua-language-server
      lua5_4
      lua54Packages.luarocks
      selene
      stylua
    ];

    # === Nix ===
    nix = [
      deadnix
      nixd
      statix
    ];
  };
}
