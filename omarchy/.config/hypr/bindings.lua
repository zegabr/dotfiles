-- ==============================================================================
-- Omarchy Hyprland Keybindings (~/.config/hypr/bindings.lua)
-- AeroSpace parity:
--   - Super + 1: Workspace 1 (auto-spawns Chrome if empty)
--   - Super + 2: Workspace 2 (auto-spawns Alacritty if empty)
--   - Super + 3..9: Omarchy defaults (switch to workspace 3..9)
--   - Super + Shift + 1..9: Omarchy defaults (move window to workspace 1..9)
--   - Super + Left / Right: Cycle full-screen stacked windows in workspace
-- ==============================================================================

-- Override Super + 1 / Super + 2 to switch workspace & spawn designated app if empty
hl.unbind("SUPER + 1")
o.bind("SUPER + 1", "Workspace 1 (Chrome)", "$HOME/.local/bin/omarchy-workspace-or-spawn 1")

hl.unbind("SUPER + 2")
o.bind("SUPER + 2", "Workspace 2 (Alacritty)", "$HOME/.local/bin/omarchy-workspace-or-spawn 2")

-- Swap between full-screen stacked windows inside the current workspace
hl.unbind("SUPER + LEFT")
hl.unbind("SUPER + RIGHT")
o.bind("SUPER + LEFT", "Previous window in workspace", "hyprctl dispatch changegroupactive b")
o.bind("SUPER + RIGHT", "Next window in workspace", "hyprctl dispatch changegroupactive f")
