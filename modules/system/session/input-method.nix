{ pkgs, ... }:

{
  # Hyprland 0.55 支持 input-method-v2 与 text-input-v3：原生 Wayland 客户端
  # 使用 Wayland 输入法协议，XWayland 客户端通过 XMODIFIERS 走 XIM。
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      waylandFrontend = true;

      addons = with pkgs; [
        qt6Packages.fcitx5-chinese-addons
        fcitx5-lua
        fcitx5-rime
      ];

      # 写入 /etc/xdg/fcitx5/profile，作为新用户的默认输入法配置：
      # 英文键盘 + Rime，Ctrl+Space 切换。
      settings.inputMethod = {
        GroupOrder."0" = "Default";
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "rime";
        };
        "Groups/0/Items/0".Name = "keyboard-us";
        "Groups/0/Items/1".Name = "rime";
      };
    };
  };
}
