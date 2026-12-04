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

  # honk 会校验配置库路径的安全性，组或其他用户可写的目录会被拒绝：
  # “configuration database path is unsafe”。因此 /etc/honk 与 /var/lib/honk
  # 归桌面用户所有但不再开放 group 写位（0750），state/ 保持 root:root 0700。
  systemd.tmpfiles.rules = [
    "d /etc/honk 0750 ${browseUser} users -"
    "d /etc/honk/config.d 0750 ${browseUser} users -"
    "d /var/lib/honk 0750 ${browseUser} users -"
    "d /var/lib/honk/state 0700 root root -"
    "z /etc/honk/config.dae 0640 ${browseUser} users -"
    "z /etc/honk/config.d/*.dae 0640 ${browseUser} users -"
    "z /var/lib/honk/*.dat 0640 ${browseUser} users -"
    "z /var/lib/honk/state/honk.db* 0600 root root -"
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
      WorkingDirectory = "/var/lib/honk";
      ExecStart = "${honk}/bin/honk-core --config ${configFile} --store db --disable-timestamp";
      ExecReload = "${honk}/bin/honk-core reload";
      Restart = "on-failure";
      RestartSec = "2s";
      TimeoutStopSec = "30s";
      LimitNOFILE = 1048576;
      LimitMEMLOCK = "infinity";
      # 保持 0077：honk 拒绝组可写的配置库，0007 会让 honk.db* 变成 0660。
      UMask = "0077";
    };
  };
}
