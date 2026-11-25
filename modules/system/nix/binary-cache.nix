{
  # 数字越小越优先。NixOS 会保留官方缓存和它的签名公钥。
  nix.settings.substituters = [
    "https://mirrors.cernet.edu.cn/nix-channels/store??priority=5"
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=10"
    "https://mirrors.ustc.edu.cn/nix-channels/store?priority=20"
    "https://mirror.sjtu.edu.cn/nix-channels/store?priority=30"
  ];
}
