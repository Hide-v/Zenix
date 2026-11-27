{ lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./users.nix
    ../../profiles/desktop.nix
    ../../profiles/home-manager.nix
    ../../modules/system/network/honk.nix
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  boot.loader.grub = {
    enable = true;
    device = "/dev/vda";
    useOSProber = true;
    fsIdentifier = "provided";
  };

  networking = {
    hostName = "nixos";

    networkmanager = {
      enable = true;
      # enp1s0 的静态 IPv4 由 networking.interfaces 管理。
      unmanaged = [ "interface-name:enp1s0" ];
    };

    interfaces.enp1s0 = {
      useDHCP = false;
      ipv4.addresses = [
        {
          address = "192.168.122.3";
          prefixLength = 24;
        }
      ];
    };

    defaultGateway = {
      address = "192.168.122.1";
      interface = "enp1s0";
    };
    nameservers = [ "192.168.122.1" ];
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
  };

  # 与这台虚拟机首次安装 NixOS 时的版本一致。
  system.stateVersion = "26.05";
}
