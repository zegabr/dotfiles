#!/bin/bash
set -euo pipefail

# ==============================================================================
# Omarchy Linux Core Setup
# Installs only what Omarchy doesn't already ship, replaces omarchy-nvim
# (LazyVim) with standalone Arch neovim + your stowed nvim config, and links
# dotfiles (including the omarchy/ Hyprland & Quickshell bar overrides).
# ==============================================================================

pkg_add() {
    if command -v omarchy >/dev/null 2>&1; then
        omarchy pkg add "$@"
    else
        sudo pacman -S --needed --noconfirm "$@"
    fi
}

pkg_drop() {
    if command -v omarchy >/dev/null 2>&1; then
        omarchy pkg drop "$@" || true
    else
        sudo pacman -Rns --noconfirm "$@" || true
    fi
}

mkdir -p ~/Downloads
cd ~/Downloads

# --- 1. Core CLI & Dev tools not pre-installed by Omarchy ---
# Already shipped by Omarchy (skipped): btop, curl, fd, fzf, git, jq, ripgrep,
# starship, unzip, wget, zip, fastfetch, docker, libreoffice, chromium, AMD Mesa/Vulkan.
CORE_PKGS=(
    cmake
    nodejs
    npm
    python
    stow
    tidy
    tmux
    tree
    unarchiver
)

# Install wl-clipboard / alacritty only if not already present
if ! command -v wl-copy >/dev/null 2>&1; then
    CORE_PKGS+=(wl-clipboard)
fi
if ! command -v alacritty >/dev/null 2>&1; then
    CORE_PKGS+=(alacritty)
fi

pkg_add "${CORE_PKGS[@]}"

# Drop unused preinstalled Omarchy apps
pkg_drop herdr obsidian

# --- 2. Upgrade-proof Neovim override (drop LazyVim, keep standalone Neovim) ---
# Omarchy bundles LazyVim via the `omarchy-nvim` package. Dropping `omarchy-nvim`
# and installing standalone `neovim` (Arch extra ships 0.12+, meeting your vim.pack
# requirement) ensures `omarchy update` never restores LazyVim over your config.
pkg_drop omarchy-nvim
pkg_add neovim

# Clean any stock LazyVim config/state left behind before stowing dotfiles
if [ -e "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
    mv "$HOME/.config/nvim" "$HOME/.config/nvim.omarchy.bak"
fi
rm -rf "$HOME/.local/share/nvim/lazy"

# Make Neovim the default editor via Omarchy CLI
if command -v omarchy >/dev/null 2>&1; then
    omarchy default editor nvim || true
fi

# --- 3. Back up conflicting stock Omarchy dotfiles before stowing ---
CONFLICT_FILES=(
    "$HOME/.config/alacritty/alacritty.toml"
    "$HOME/.config/starship.toml"
    "$HOME/.config/hypr/autostart.lua"
    "$HOME/.config/hypr/bindings.lua"
    "$HOME/.config/hypr/hyprsunset.conf"
    "$HOME/.config/hypr/input.lua"
    "$HOME/.config/hypr/looknfeel.lua"
    "$HOME/.config/omarchy/shell.json"
    "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"
    "$HOME/.config/tmux/tmux.conf"
)
for f in "${CONFLICT_FILES[@]}"; do
    if [ -e "$f" ] && [ ! -L "$f" ]; then
        mv "$f" "${f}.omarchy.bak"
    fi
done

# --- 4. Clone & symlink dotfiles (auto-stows `omarchy` package via install.sh) ---
if [ -d "$HOME/dotfiles" ]; then
    (cd "$HOME/dotfiles" && source install.sh)
else
    bash <(curl -sSL https://raw.githubusercontent.com/zegabr/dotfiles/main/scripts/installers/install_dotfiles.sh)
fi

# Ensure ~/.local/bin scripts are executable
chmod +x "$HOME/.local/bin/xclip" "$HOME/.local/bin/omarchy-google-task" 2>/dev/null || true

# Enable custom Quickshell top-bar sysstats plugin, opaque windows, nightlight, and theme
if command -v omarchy >/dev/null 2>&1; then
    omarchy plugin enable user.sysstats >/dev/null 2>&1 || true
    omarchy theme set hackerman >/dev/null 2>&1 || true
    omarchy theme bg set /usr/share/omarchy/themes/last-horizon/backgrounds/4-new-horizons.jpg >/dev/null 2>&1 || true
    omarchy hyprland window transparency opaque >/dev/null 2>&1 || true
    omarchy restart hyprsunset >/dev/null 2>&1 || true
    omarchy webapp install "Nightride FM" "https://www.youtube.com/@NightrideFM" "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/youtube.png" >/dev/null 2>&1 || true
fi

# Disable Superwhisper dictation service and top-bar panel
if command -v superwhisper >/dev/null 2>&1; then
    superwhisper general set launchAtLogin false >/dev/null 2>&1 || true
    superwhisper shortcuts set toggle none >/dev/null 2>&1 || true
    superwhisper shortcuts set hold none >/dev/null 2>&1 || true
fi
systemctl --user disable --now superwhisper.service >/dev/null 2>&1 || true
rm -f "$HOME/.config/omarchy/plugins/superwhisper-panel" 2>/dev/null || true

# --- 5. Shell & personal notes setup ---
if [ -f "$HOME/.ssh/config" ] && grep -q zegabr "$HOME/.ssh/config"; then
    cd "$HOME"
    if [ ! -d "$HOME/notes" ]; then
        git clone git@github.com:zegabr/notes.git
    fi
fi

if [ ! -f "$HOME/.bash_aliases_work" ]; then
    echo -e "#!/bin/bash\n" > "$HOME/.bash_aliases_work"
fi

# Only append `source ~/.bash_aliases` if ~/.bashrc doesn't already source it
touch "$HOME/.bashrc"
if ! grep -Eq '(\.|source)[[:space:]]+(~|\$HOME)?/?\.bash_aliases' "$HOME/.bashrc"; then
    echo -e "\nsource ~/.bash_aliases" >> "$HOME/.bashrc"
fi

cd "$HOME/dotfiles"

echo ""
echo "=========================================================================="
echo "Omarchy core setup complete!"
echo "Neovim version: $(nvim --version | head -n 1)"
echo "Next step: run omarchy_extra.sh for Gaming (Steam/Heroic), Chrome, and apps:"
echo "  bash ~/dotfiles/scripts/setup/omarchy_extra.sh"
echo "=========================================================================="
