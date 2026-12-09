{ pkgs, ... }:

{
  # Bennu 自带 user 单元和 D-Bus 激活文件，注册后 `systemctl --user status
  # bennu-search.service` 才能找到它们。NixOS 的 systemd.packages 只让单元
  # 可见，不会自动启用，启用由 home/apps/modules/bennu.nix 负责。
  systemd.packages = [ pkgs.bennu ];

  services.dbus.packages = [ pkgs.bennu ];

  # 让 Bennu 参与文件选择器 portal；是否真正用它由 portals.conf 决定。
  xdg.portal.extraPortals = [ pkgs.bennu ];

  # 把「打开文件夹」交给 Bennu。
  xdg.mime.defaultApplications."inode/directory" = "bennu.desktop";
}
