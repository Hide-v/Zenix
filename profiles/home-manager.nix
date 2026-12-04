{ home-manager, ... }:

{
  imports = [ home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # 首次由 Nix 接管手写文件（如 ~/.gnupg/gpg-agent.conf）时，
    # 自动改名为 <文件>.hm-backup，而不是中止激活。
    backupFileExtension = "hm-backup";
  };
}
