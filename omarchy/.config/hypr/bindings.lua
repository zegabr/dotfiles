-- ==============================================================================
-- Omarchy Hyprland Keybindings (~/.config/hypr/bindings.lua)
-- AeroSpace parity:
--   - Super + 1: Workspace 1 (auto-spawns Chrome if empty)
--   - Super + 2: Workspace 2 (auto-spawns Alacritty if empty)
--   - Super + 3: Workspace 3 (auto-spawns Discord if empty)
--   - Super + 4: Workspace 4 (auto-spawns Steam if empty)
--   - Super + 5: Workspace 5 (auto-spawns Nightride FM if empty)
--   - Super + 6..9: Omarchy defaults (switch to workspace 6..9)
--   - Super + Shift + 1..9: Omarchy defaults (move window to workspace 1..9)
--   - Super + Left / Right: Cycle full-screen stacked windows in workspace
--   - Super + N: Open a new stacked full-screen window of the current app
-- ==============================================================================

local discord_cmd = o.cmd_present("discord")
  and o.launch("discord")
  or o.launch_webapp("https://discord.com/channels/@me")
local steam_cmd = o.launch("steam")
local nightride_cmd = o.launch_webapp("https://www.youtube.com/@NightrideFM")

local function workspace_or_spawn(slot, cmd)
  local focus_ws = o.workspaces.focus(slot)
  return function()
    focus_ws()
    local ws = hl.get_active_workspace()
    if not ws or (ws.windows or 0) == 0 then
      hl.exec_cmd(cmd)
    end
  end
end

local function spawn_new_current_app()
  local win = hl.get_active_window()
  local class = win and (win.class or "") or ""

  if class:match("^[gG]oogle%-chrome$") or class:match("^[cC]hromium$") then
    hl.exec_cmd(o.launch("google-chrome-stable --new-window"))
  elseif class:match("^[aA]lacritty$") then
    hl.exec_cmd(o.launch("alacritty"))
  elseif class:match("^chrome%-discord%.com__") or class:match("^[dD]iscord$") then
    hl.exec_cmd(discord_cmd)
  elseif class:match("^chrome%-www%.youtube%.com__@NightrideFM") then
    hl.exec_cmd(nightride_cmd)
  elseif class ~= "" and o.cmd_present(class:lower()) then
    hl.exec_cmd(o.launch(class:lower()))
  else
    -- Empty workspace fallback for designated workspaces
    local ws = hl.get_active_workspace()
    if ws and ws.id == 1 then
      hl.exec_cmd(o.launch("google-chrome-stable --new-window"))
    elseif ws and ws.id == 2 then
      hl.exec_cmd(o.launch("alacritty"))
    elseif ws and ws.id == 3 then
      hl.exec_cmd(discord_cmd)
    elseif ws and ws.id == 4 then
      hl.exec_cmd(steam_cmd)
    elseif ws and ws.id == 5 then
      hl.exec_cmd(nightride_cmd)
    end
  end
end

-- Override Super + 1..5 (bound by keycode in Omarchy's tiling.lua)
-- to switch workspace & spawn designated app if empty
o.rebind("SUPER + code:10", "Workspace 1 (Chrome)", workspace_or_spawn(1, o.launch("google-chrome-stable --new-window")))
o.rebind("SUPER + code:11", "Workspace 2 (Alacritty)", workspace_or_spawn(2, o.launch("alacritty")))
o.rebind("SUPER + code:12", "Workspace 3 (Discord)", workspace_or_spawn(3, discord_cmd))
o.rebind("SUPER + code:13", "Workspace 4 (Steam)", workspace_or_spawn(4, steam_cmd))
o.rebind("SUPER + code:14", "Workspace 5 (Nightride FM)", workspace_or_spawn(5, nightride_cmd))

-- Swap between full-screen stacked windows inside the current workspace
o.rebind("SUPER + LEFT", "Previous window in workspace", hl.dsp.group.prev())
o.rebind("SUPER + RIGHT", "Next window in workspace", hl.dsp.group.next())

-- Open a new stacked full-screen window of the current app
o.bind("SUPER + N", "New window of current app", spawn_new_current_app)

-- Copy selected region screenshot straight to clipboard (matches macOS Ctrl+Opt+Cmd+P)
o.bind("CTRL + ALT + SUPER + P", "Screenshot region to clipboard", "omarchy capture screenshot region copy")

-- Quick Google Task capture in a floating Neovim popup
o.rebind("SUPER + T", "New Google Task", "omarchy-launch-tui --app-id=TUI.float --title='New Google Task' omarchy-google-task")

-- Open file manager (Folio) with Super + E
o.bind("SUPER + E", "File manager", { omarchy = "files" })

-- Open Omarchy calendar popup panel with Super + D
o.bind("SUPER + D", "Calendar", { panel = "omarchy.clock" })

-- Open Steam on Workspace 4
o.rebind("SUPER + S", "Steam", workspace_or_spawn(4, steam_cmd))

-- Disable Omarchy dictation shortcuts so they don't wake Superwhisper
hl.unbind("ALT + SPACE")
hl.unbind("ALT + Alt_R")
