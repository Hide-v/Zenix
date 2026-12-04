{ lib, pkgs, ... }:

{
  # Git 凭据链路：GCM 获取 token → GPG 加密 → pass 存入 ~/.password-store。
  programs.git = {
    enable = true;
    # git 由 packages.nix 的 system 组统一提供。
    package = null;

    settings = {
      user = {
        name = "Hide-v";
        email = "vcmingri19@outlook.com";
      };
      credential = {
        helper = "manager";
        credentialStore = "gpg";
        "https://github.com".provider = "github";
      };
    };
  };

  programs.gpg.enable = true;

  # gpg-agent 缓存口令一年，并允许 gpg-preset-passphrase 预填。
  services.gpg-agent = {
    enable = true;
    enableSshSupport = false;
    pinentry.package = pkgs.pinentry-qt;
    defaultCacheTtl = 31536000;
    maxCacheTtl = 31536000;
    extraConfig = "allow-preset-passphrase";
  };

  # 口令文件本身是本地机密，不入库；这里只保证目录存在且权限收敛。
  home.activation.zenix-gpg-dir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p -m 700 "$HOME/.config/gpg"
  '';
}
