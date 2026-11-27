{ pkgs, ... }:

let
  honk = pkgs.callPackage ../../../pkgs/honk-core.nix { };
  configFile = "/etc/honk/config.dae";
in
{
  environment.systemPackages = [ honk ];

  boot.kernelModules = [
    "nfnetlink_queue"
    "nft_queue"
  ];

  systemd.tmpfiles.rules = [ "d /etc/honk 0700 root root -" ];

  systemd.services.honk-core = {
    description = "Honk transparent proxy engine";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    conflicts = [ "dae.service" ];

    unitConfig.ConditionPathExists = configFile;

    serviceConfig = {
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
