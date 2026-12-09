{ lib, ... }:

{
  # 数字越小越优先。官方缓存的优先级为 40，镜像作为后备。
  nix.settings.substituters = lib.mkForce [
    "https://cache.nixos.org/"
    # CachyOS 内核的构建结果由 xddxdd 的 Hydra 推到 Attic；
    # 命中不了这个缓存就会在本机从源码编译内核。
    "https://cache.lantian.pub/lantian?priority=45"
    # Bennu 是大型 Rust 工程，命中这个缓存就不会在本机源码编译。
    "https://bennu.cachix.org?priority=46"
    "https://mirrors.cernet.edu.cn/nix-channels/store?priority=50"
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=60"
    "https://mirrors.ustc.edu.cn/nix-channels/store?priority=70"
    "https://mirror.sjtu.edu.cn/nix-channels/store?priority=80"
  ];

  # 追加 lantian 的签名公钥，同时保留 NixOS 默认的 cache.nixos.org 公钥。
  nix.settings.trusted-public-keys = lib.mkAfter [
    "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    "bennu.cachix.org-1:E+Sn0e5rPRSzreRVPQ+kCKXRFxL/0mxu3BiD6+FXXAg="
  ];
}
