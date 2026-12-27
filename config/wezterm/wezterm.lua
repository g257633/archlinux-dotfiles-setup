local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.color_scheme = "Noctalia"
config.font = wezterm.font("CaskaydiaMono Nerd Font")
config.font_size = 18
config.default_prog = { "/usr/bin/fish", "-l" }
config.window_padding = { left = 6, right = 6, top = 10, bottom = 10 }
config.window_background_opacity = 0.85
config.window_decorations = "TITLE | RESIZE"

config.window_frame = {
  active_titlebar_bg = "#f2f2f3",
  inactive_titlebar_bg = "#afb1b6",
  active_titlebar_fg = "#151b28",
  inactive_titlebar_fg = "#151b28",
  active_titlebar_border_bottom = "#1c2536",
  inactive_titlebar_border_bottom = "#1c2536",
  button_fg = "#151b28",
  button_bg = "#f2f2f3",
  button_hover_fg = "#151b28",
  button_hover_bg = "#6792e4",
}

config.window_close_confirmation = "NeverPrompt"
config.hide_tab_bar_if_only_one_tab = true
config.automatically_reload_config = true

return config
