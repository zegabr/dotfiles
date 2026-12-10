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

-- Route designated apps to their dedicated workspaces (matching AeroSpace rules)
if hl.windowrule then
    hl.windowrule({ match = { class = "^(google-chrome|Google-chrome|chromium)$" }, workspace = "1" })
    hl.windowrule({ match = { class = "^(Alacritty|alacritty)$" }, workspace = "2" })
end
