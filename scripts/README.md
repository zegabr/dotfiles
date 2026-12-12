# What the scripts do

- Run `bash scripts/setup/omarchy_core.sh` for Omarchy Linux core setup (CLI/dev tools not bundled by Omarchy, upgrade-proof Neovim override dropping `omarchy-nvim`, Hyprland AeroSpace-style window management, Quickshell top bar & `sysstats` plugin, Hackerman theme + Last Horizon wallpaper, nightlight, and disabling Superwhisper).
- Run `bash scripts/setup/omarchy_extra.sh` for Omarchy extra tools: Windows dual-boot RTC + `systemd-boot` `@saved` default, Go/Rust dev-envs, Piper (`libratbag`) for Logitech mice, AMD gaming setup (Steam, Heroic, ProtonUp-Qt), native Discord, Telegram, qBittorrent, Pandoc, and Impression.
- Run `bash scripts/setup/macos_core.sh` for macOS bootstrap.
- Run `bash scripts/setup/macos_defaults.sh` for macOS system defaults.
- Run `bash scripts/installers/setup_cp.sh` for competitive programming setup.

See `setup/` and `installers/` for individual module scripts.

## Google Tasks Quick Capture (`Super + Space` → `task`)

Opens a floating Neovim popup (`omarchy-google-task`) where the first line becomes the task title, the remaining lines become the description (with the current timestamp appended), and the task is created for today in Google Tasks / Google Calendar.

Credentials are **never** stored in git. On a fresh machine (or anytime you run `omarchy-google-task --setup`):

1. Open [Google Cloud Console](https://console.cloud.google.com/) and create (or select) a project.
2. Go to **APIs & Services → Library**, search for **Google Tasks API**, and click **Enable**.
3. Go to **Google Auth platform → Branding** and fill the required fields so you can publish:
   - App name, User support email, Developer contact email
   - Application home page & Privacy policy link (e.g. `https://github.com/zegabr/dotfiles`)
   - **Authorized domains** → **+ Add domain**: `github.com` → **Save**.
4. Go to **Google Auth platform → Audience** → Audience: **External** → click **Publish app** (no Google verification needed for personal use; publishing avoids the 7-day token expiry of Testing mode).
5. Go to **Clients** (or **Credentials → Create Credentials → OAuth client ID**) → Application type: **Desktop app** → **Download JSON**.
6. Save it outside git:
   ```bash
   mkdir -p ~/.config/google-task
   mv ~/Downloads/client_secret_*.json ~/.config/google-task/client_secret.json
   chmod 600 ~/.config/google-task/client_secret.json
   ```
7. Authorize once in your browser:
   ```bash
   omarchy-google-task --auth
   ```
   On the *"Google hasn't verified this app"* warning, click **Advanced → Go to `<app name>` → Continue**. This saves an auto-refreshing `~/.config/google-task/token.json` (`chmod 600`) that stays logged in permanently.
