{
  config,
  pkgs,
  ...
}:

let
  honk = pkgs.callPackage ../../../pkgs/honk-core.nix { };
  configFile = "/etc/honk/config.dae";
  browseUser = config.users.users.sweet.name;
in
{
  environment.systemPackages = [ honk ];

  boot.kernelModules = [
    "nfnetlink_queue"
    "nft_queue"
  ];

  # 配置和数据目录归桌面用户所有，users 组拥有读写执行权限，other 保持关闭。
  # 这样 sweet 无需 sudo 即可改配置、替换 .dat 和复制 state 快照。
  # 人工安装文件后文件属主仍是 root，执行一次 sudo systemd-tmpfiles --create 即可修正。
  systemd.tmpfiles.rules = [
    "d /etc/honk 0770 ${browseUser} users -"
    "d /etc/honk/config.d 0770 ${browseUser} users -"
    "d /var/lib/honk 0770 ${browseUser} users -"
    "d /var/lib/honk/state 0770 ${browseUser} users -"
    "z /etc/honk/config.dae 0660 ${browseUser} users -"
    "z /etc/honk/config.d/*.dae 0660 ${browseUser} users -"
    "z /var/lib/honk/*.dat 0660 ${browseUser} users -"
    "z /var/lib/honk/state/honk.db* 0660 ${browseUser} users -"
  ];

  systemd.services.honk-core = {
    description = "Honk transparent proxy engine";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    conflicts = [ "dae.service" ];

    unitConfig.ConditionPathExists = configFile;

    serviceConfig = {
      # Geo 数据（geoip.dat、geosite.dat）不随包提供，由 honk 的 assets.geodata
      # 子系统自行下载。这里显式把 asset 查找指向配置目录。
      Environment = [ "DAE_LOCATION_ASSET=/var/lib/honk" ];
      Type = "notify";
      User = "root";
      # 目录所有权由 tmpfiles 决定，不用 StateDirectory，避免每次启动把
      # /var/lib/honk 重置成 root:root 0700。
      Group = "users";
      WorkingDirectory = "/var/lib/honk";
      ExecStart = "${honk}/bin/honk-core --config ${configFile} --store db --disable-timestamp";
      ExecReload = "${honk}/bin/honk-core reload";
      Restart = "on-failure";
      RestartSec = "2s";
      TimeoutStopSec = "30s";
      LimitNOFILE = 1048576;
      LimitMEMLOCK = "infinity";
      # 服务新建的文件（honk.db、下载的 .dat）归组 users，桌面用户可直接改写。
      UMask = "0007";
    };
  };
}
