{ pkgs, ... }:

{
  # 上游只安装 bennu-search.service，不自动启用；这里用 systemd 的 wants 目录
  # 建一个声明式符号链接，效果等同 `systemctl --user enable bennu-search.service`，
  # 但不复制单元内容，保留上游的沙箱配置。
  xdg.configFile."systemd/user/default.target.wants/bennu-search.service".source =
    "${pkgs.bennu}/lib/systemd/user/bennu-search.service";
}
