{ ... }:

{
  # Luciole 没有字体配置项，它按 GNOME font-name → GTK settings.ini 的
  # gtk-font-name 顺序取系统字体。这里统一设置，GTK 应用与 Luciole 一起生效。
  gtk = {
    enable = true;
    font = {
      name = "Maple Mono NF CN";
      size = 11;
    };
  };
}
