{ pkgs, ... }:

{
  environment.systemPackages = [ (pkgs.callPackage ../../../pkgs/qylock.nix { }) ];
  security.pam.services.qylock = { };

  services.displayManager.sddm = {
    enable = true;
    wayland = {
      enable = true;

      # NixOS 的 Weston kiosk greeter 在这台机器上能通过 wl_pointer.set_cursor
      # 设光标但屏幕上不显示（qylock issue #95），换 KWin 后光标正常。
      # 需要额外的 KWin 和 layer-shell-qt，由 NixOS SDDM 模块自动加入。
      compositor = "kwin";
    };
    theme = "R1999_1";

    # 冷启动时 greeter 合成器（kwin_wayland）从 HDD 加载较慢，原版 15 秒的
    # wayland socket 等待容易超时导致第一个 greeter 失败、密码提示出现两次。
    # 放宽到 60 秒。
    package = pkgs.kdePackages.sddm.override {
      sddm-unwrapped = pkgs.kdePackages.sddm-unwrapped.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/helper/waylandsocketwatcher.cpp \
            --replace-fail "m_timer.setInterval(15000);" "m_timer.setInterval(60000);"
        '';
      });
    };
    extraPackages = with pkgs.qt6; [
      qt5compat
      qtmultimedia
      qtsvg
    ];
  };

  # 把 Umbriel 的 wayland-sessions/umbriel.desktop 注册进 SDDM 的会话列表。
  # 这里只注册会话入口，不启用 programs.umbriel（不配 portal、不写配置）。
  services.displayManager.sessionPackages = [ pkgs.umbriel ];
}
