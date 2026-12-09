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

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";
  i18n.extraLocales = [ "en_US.UTF-8/UTF-8" ];

  programs.nh = {
    enable = true;
    flake = "/home/sweet/zenix";
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 5";
    };
  };

  # CachyOS 打过补丁的内核，命名空间由 flake 的
  # nix-cachyos-kernel.overlays.pinned 提供（固定用该 input 自带的 nixpkgs，
  # 保证能命中它的二进制缓存，不必在本机源码编译）。
  # latest 是稳定版 + CachyOS 默认调优；要更长的支持周期改成 linuxPackages-cachyos-lts。
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 5;

      # CachyOS 的 Limine 通过这个固定路径启动当前 NixOS 引导代。
      # 只在更新引导配置时生成 UKI，普通开机时直接使用已有镜像。
      extraInstallCommands = ''
        (
          generation="$1"
          uki_dir=${lib.escapeShellArg "${config.boot.loader.efi.efiSysMountPoint}/EFI/Linux"}
          ${pkgs.coreutils}/bin/mkdir -p -- "$uki_dir"
          tmp_dir=$(${pkgs.coreutils}/bin/mktemp -d "$uki_dir/.zenix-uki.XXXXXX")
          trap '${pkgs.coreutils}/bin/rm -rf -- "$tmp_dir"' EXIT

          ${pkgs.systemdUkify}/lib/systemd/ukify build \
            --linux "$generation/kernel" \
            --initrd "$generation/initrd" \
            --stub "${config.systemd.package}/lib/systemd/boot/efi/linuxx64.efi.stub" \
            --cmdline "init=$generation/init $(< "$generation/kernel-params")" \
            --os-release "@$generation/etc/os-release" \
            --output "$tmp_dir/nixos.efi"
          ${pkgs.coreutils}/bin/mv -fT -- "$tmp_dir/nixos.efi" "$uki_dir/nixos.efi"
        )
      '';
    };
    efi = {
      efiSysMountPoint = "/boot";
      canTouchEfiVariables = false;
    };
    timeout = 1;
  };

  # Both filesystems live on the same HDD. Compression only applies to newly
  # written data, and noatime removes a write for every file read.
  fileSystems."/".options = [ "noatime" "compress=zstd:1" ];
  fileSystems."/home".options = [ "noatime" "compress=zstd:1" ];

  # No physical swap is configured. Use compressed RAM instead so occasional
  # memory pressure does not force the HDD to thrash.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  # Rebuilding the man index costs a lot of HDD I/O during boot and is rarely
  # used on this machine. Keep man pages available without the cache.
  documentation.man.cache = {
    enable = false;
    generateAtRuntime = false;
  };

  networking = {
    hostName = "nixos";

    networkmanager = {
      enable = true;
    };

  };

  services.openssh = {
    enable = true;
    openFirewall = true;
  };

  # 与这台虚拟机首次安装 NixOS 时的版本一致。
  system.stateVersion = "26.05";
}
