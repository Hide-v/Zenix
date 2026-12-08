{ pkgs, ... }:

let
  packages = import ../packages.nix { inherit pkgs; };
in
{
  imports = [
    ../modules/system/apps/astronvim.nix
    ../modules/system/nix/binary-cache.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Nix 2.35 起支持按 systemd 时间跨度过期清理 /nix/var/log/nix/drvs，
  # 避免构建日志无限堆积。
  nix.buildLogRetention = "30d";

  environment.systemPackages = packages.system;
}
