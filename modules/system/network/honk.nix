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

  # 目录保持 0700，只给桌面用户附加浏览用的 ACL，不放开 other。
  systemd.tmpfiles.rules = [
    "d /etc/honk 0700 root root -"
    "d /etc/honk/config.d 0700 root root -"
    "a+ /etc/honk - - - - u:${browseUser}:r-x"
    "a+ /etc/honk/config.d - - - - u:${browseUser}:r-x"
    "a+ /var/lib/honk - - - - u:${browseUser}:r-x"
    "a+ /var/lib/honk/state - - - - u:${browseUser}:r-x"
    "a+ /etc/honk/*.dae - - - - u:${browseUser}:r--"
    "a+ /etc/honk/config.d/*.dae - - - - u:${browseUser}:r--"
    "a+ /var/lib/honk/*.dat - - - - u:${browseUser}:r--"
    "a+ /var/lib/honk/state/honk.db* - - - - u:${browseUser}:r--"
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
      # 子系统自行下载。这里显式让 asset 查找覆盖 StateDirectory。
      Environment = [ "DAE_LOCATION_ASSET=/var/lib/honk" ];
      Type = "notify";
      User = "root";
      StateDirectory = "honk";
      StateDirectoryMode = "0700";
      WorkingDirectory = "/var/lib/honk";
      ExecStart = "${honk}/bin/honk-core --config ${configFile} --store db --disable-timestamp";
      ExecReload = "${honk}/bin/honk-core reload";
      Restart = "on-failure";
      RestartSec = "2s";
      TimeoutStopSec = "30s";
      LimitNOFILE = 1048576;
      LimitMEMLOCK = "infinity";
      UMask = "0077";
    };
  };
}
