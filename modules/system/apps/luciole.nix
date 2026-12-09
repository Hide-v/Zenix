{ luciole, pkgs, ... }:

{
  # 用上游 flake 的 NixOS 模块，它把 programs.luciole.package 默认指向该 flake
  # 自己的产物（与 noctalia.cachix.org 的缓存键一致，不要给 input 加 follows）。
  imports = [ luciole.nixosModules.default ];

  programs.luciole.enable = true;

  # Trash、sftp/smb/WebDAV 等位置依赖 GVfs 的 user 服务。
  services.gvfs.enable = true;

  # 文件选择器：Luciole 提供 xdg-desktop-portal 的 FileChooser 实现。
  xdg.portal.extraPortals = [
    luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.xdg-desktop-portal-gtk
  ];

  # Hyprland 会话的 portal 偏好：其余接口继续走 hyprland/gtk，
  # 只有 FileChooser 优先交给 Luciole，gtk 作为后备。
  xdg.portal.config.hyprland = {
    default = [
      "hyprland"
      "gtk"
    ];
    "org.freedesktop.impl.portal.FileChooser" = [
      "luciole"
      "gtk"
    ];
  };

  # 双击文件夹默认用它打开。
  xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
}
