# What the scripts do

- Run `bash setup/omarchy_core.sh` for Omarchy Linux core setup (CLI/dev tools not bundled by Omarchy, upgrade-proof Neovim override dropping `omarchy-nvim`, Hyprland AeroSpace-style window management, and Quickshell top bar).
- Run `bash setup/omarchy_extra.sh` for Omarchy extra tools, Windows dual-boot clock fix, and AMD gaming setup (Steam, Heroic, ProtonUp-Qt, Chrome, Discord, Telegram, qBittorrent, Pandoc, Impression).
- Run `bash setup/core.sh` for basic setup including bash aliases, nvim, tmux, starship, rust tooling like ripgrep, bat, etc. (ideal for initial setup on Ubuntu/Debian machines).
- Run `bash setup/extra.sh` for extra tools and desktop applications.
- Run `bash setup/macos_core.sh` for macOS bootstrap.
- Run `bash setup/wsl.sh` for WSL bootstrap.
- Run `bash installers/setup_cp.sh` for competitive programming setup.

See `setup/` and `installers/` for individual module scripts.
