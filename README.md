# dotfiles

My dotfiles manager (GNU Stow).

## What it has?
- Neovim (as a fully featured IDE) + tmux + Starship + bash utilities
- Omarchy Linux overrides (Hyprland AeroSpace-style bindings, Quickshell bar & `sysstats` plugin, Hackerman theme + Last Horizon wallpaper, dock & nightlight)
- macOS overrides (AeroSpace, iTerm2, macOS defaults)
- Hardware configs in `hardware/` (Keychron K7 Pro layout)

## Here is how to use it
### For ssh default key setup
`bash <(curl -sSL https://raw.githubusercontent.com/zegabr/dotfiles/main/scripts/installers/setup_ssh.sh)`

#### For additional ssh key setup (useful for multiple ssh keys in same computer, i.e. personal and work)
`bash <(curl -sSL https://raw.githubusercontent.com/zegabr/dotfiles/main/scripts/installers/add_ssh_key.sh)`

## You only need one of the following
### 1- For Omarchy Linux (Arch + Hyprland + Quickshell):
Core setup (missing CLI/dev tools, upgrade-proof Neovim override without LazyVim, AeroSpace-style Hyprland bindings, Quickshell top bar with white CPU/RAM/SSD stats, Hackerman theme, right-side hidden dock, nightlight, Superwhisper disabled):
`bash <(curl -sSL https://raw.githubusercontent.com/zegabr/dotfiles/main/scripts/setup/omarchy_core.sh)`

Extra setup (Windows dual-boot RTC + `systemd-boot` `@saved` default, Go/Rust dev-envs, Piper/Logitech G203 mouse config, AMD gaming via Steam/Heroic/ProtonUp-Qt, native Discord, Telegram, qBittorrent, Pandoc, Impression):
`bash <(curl -sSL https://raw.githubusercontent.com/zegabr/dotfiles/main/scripts/setup/omarchy_extra.sh)`

### 2- For macOS setup with core features:
`bash <(curl -sSL https://raw.githubusercontent.com/zegabr/dotfiles/main/scripts/setup/macos_core.sh)`
