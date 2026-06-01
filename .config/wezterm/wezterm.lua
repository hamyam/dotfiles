-- Pull in the wezterm API
local wezterm = require("wezterm")

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices

-- For example, changing the color scheme:
config.color_scheme = "tokyonight_moon"
config.window_background_opacity = 0.9

-- Tab bar disabled in favor of tmux status bar
config.enable_tab_bar = false

config.font = wezterm.font("Fira Code Nerd Font Mono")
config.font_size = 16

-- Keybindings moved to tmux. Only keep bindings that need to pass through to tmux.
config.keys = {
	{
		key = "V",
		mods = "CTRL|SHIFT",
		action = wezterm.action.PasteFrom("Clipboard"),
	},
}
-- Disable Ctrl+W so it passes through to tmux for pane closing
config.disable_default_key_bindings = true

config.mouse_bindings = {
	{
		event = { Down = { streak = 1, button = "Right" } },
		mods = "NONE",
		action = wezterm.action.PasteFrom("PrimarySelection"),
	},
}

-- Performance Optimizations
config.front_end = "WebGpu" -- GPU acceleration
config.webgpu_power_preference = "HighPerformance"
config.max_fps = 60 -- Match monitor refresh rate
config.scrollback_lines = 10000
-- Disabled: incompatible with tmux (causes backspace issues)
-- config.enable_kitty_keyboard = true
-- config.enable_csi_u_key_encoding = true

-- and finally, return the configuration to wezterm
return config
