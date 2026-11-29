{
  # Deploy the Lua modules alongside the system-managed Hyprland package.
  xdg.configFile = {
    "hypr/hyprland.lua".source = ../hyprland/hyprland.lua;
    "hypr/binds.lua".source = ../hyprland/binds.lua;
    "hypr/noctalia.lua".source = ../hyprland/noctalia.lua;
    "hypr/userprefs.lua".source = ../hyprland/userprefs.lua;
  };
}
