{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./users.nix
    ../../profiles/desktop.nix
    ../../profiles/home-manager.nix
    ../../modules/system/network/honk.nix
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 5;
    };
    efi = {
      efiSysMountPoint = "/boot";
      canTouchEfiVariables = false;
    };
    timeout = 3;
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

  # 供 CachyOS 的 Limine 直接启动：每次激活生成固定文件名的 UKI。
  # UKI 内嵌内核、initrd 和命令行，因此 Limine 只需固定指向 /boot/EFI/Linux/nixos.efi。
  system.activationScripts.zenix-uki = {
    deps = [ ];
    text = ''
      uki=/boot/EFI/Linux
      ${pkgs.coreutils}/bin/mkdir -p "$uki"
      ${pkgs.coreutils}/bin/rm -f "$uki/.nixos.efi.tmp"
      if ${pkgs.systemdUkify}/lib/systemd/ukify build \
           --linux "$systemConfig/kernel" \
           --initrd "$systemConfig/initrd" \
           --stub "${config.systemd.package}/lib/systemd/boot/efi/linuxx64.efi.stub" \
           --cmdline "init=$systemConfig/init ${lib.concatStringsSep " " config.boot.kernelParams}" \
           --os-release "@$systemConfig/etc/os-release" \
           --output "$uki/.nixos.efi.tmp"; then
        ${pkgs.coreutils}/bin/mv -f "$uki/.nixos.efi.tmp" "$uki/nixos.efi"
      else
        ${pkgs.coreutils}/bin/rm -f "$uki/.nixos.efi.tmp"
        echo "zenix-uki: failed to build /boot/EFI/Linux/nixos.efi" >&2
      fi
    '';
  };

  # 与这台虚拟机首次安装 NixOS 时的版本一致。
  system.stateVersion = "26.05";
}
