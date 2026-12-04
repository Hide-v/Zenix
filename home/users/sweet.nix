{
  imports = [
    ../profiles/common.nix
    ../apps/modules/fish.nix
    ../apps/modules/kitty.nix
    ../apps/modules/noctalia.nix
    ../apps/modules/cursor.nix
  ];

  # 与这个用户的首个 Home Manager 配置版本一致。
  home.stateVersion = "26.05";
}
