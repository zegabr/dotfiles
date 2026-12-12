-- ==============================================================================
-- Omarchy Hyprland Look & Feel (~/.config/hypr/looknfeel.lua)
-- AeroSpace parity: zero animations, zero gaps, full-screen stacked groups,
-- and fixed workspace routing for Chrome (WS 1) and Alacritty (WS 2).
-- ==============================================================================

hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 0,
    },
    decoration = {
        rounding = 0,
    },
    animations = {
        enabled = false,
    },
    group = {
        auto_group = true,
        insert_after_current = true,
        focus_removed_window = true,
        groupbar = {
            enabled = false,
        },
    },
})

-- Slight transparency on terminals so the wallpaper/theme subtly shows through
-- (drop Omarchy's transparent-window tag so the opaque toggle doesn't override it)
o.window({ tag = "terminal" }, { tag = "-transparent-window", opacity = "0.80 0.75" })

-- Automatically stack tiled windows into a full-screen group (AeroSpace accordion parity)
o.window({ float = false }, { group = "set" })

-- Route designated apps to their dedicated workspaces (matching AeroSpace rules)
o.window("^(google-chrome|Google-chrome|chromium)$", { workspace = "1" })
o.window("^(Alacritty|alacritty)$", { workspace = "2" })
o.window("^(chrome-discord\\.com__.*|[dD]iscord)$", { workspace = "3" })
o.window("^steam$", { workspace = "4" })
-- Keep Steam Big Picture Mode full-screen (Omarchy's default steam.lua floats non-"^Steam$" windows)
o.window({ class = "^steam$", title = "^Steam Big Picture Mode$" }, { tile = true, fullscreen = true })
o.window("^chrome-www\\.youtube\\.com__@NightrideFM.*$", { workspace = "5" })
