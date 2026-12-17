{
  # SDDM greeter 以 `sddm` 用户启动，只能看到 `/etc/pam/environment` 里的变量。
  # 不设置光标主题时，Qt Wayland greeter 找不到可用的 cursor theme，注销后
  # 回到 greeter 界面就没有鼠标指针，没法点选会话。
  environment.sessionVariables = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";

    # UWSM 的 wayland-session-waitenv.service 与 wayland-wm@.service 默认
    # TimeoutStartSec=30。冷启动时 Hyprland 在这台 HDD 机器上发布
    # WAYLAND_DISPLAY/HYPRLAND_INSTANCE_SIGNATURE 可能超过 30 秒，超时后
    # 会话被杀、SDDM 重新显示登录界面，于是需要输入两次密码。放宽到 120 秒。
    UWSM_WAIT_VARNAMES_TIMEOUT = "120";
  };
}
