{ lib, ... }:

{
  # 数字越小越优先。官方缓存的优先级为 40，镜像作为后备。
  nix.settings.substituters = lib.mkForce [
    "https://cache.nixos.org/"
    "https://mirrors.cernet.edu.cn/nix-channels/store?priority=50"
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=60"
    "https://mirrors.ustc.edu.cn/nix-channels/store?priority=70"
    "https://mirror.sjtu.edu.cn/nix-channels/store?priority=80"
  ];
}
