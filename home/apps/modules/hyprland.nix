{
  # Deploy the Lua modules alongside the system-managed Hyprland package.
  xdg.configFile = {
    "hypr/hyprland.lua".source = ../hyprland/hyprland.lua;
    "hypr/binds.lua".source = ../hyprland/binds.lua;
    # Noctalia uses hypr/noctalia.lua for its generated color template.
    "hypr/noctalia_rules.lua".source = ../hyprland/noctalia_rules.lua;
    "hypr/userprefs.lua".source = ../hyprland/userprefs.lua;
    "hypr/hypridle.conf".source = ../hyprland/hypridle.conf;
  };
}
