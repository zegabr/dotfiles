#!/bin/bash
set -euo pipefail

# ==============================================================================
# Omarchy Linux Extra Setup
# Interactive setup for dual-boot clock fix, dev environments (Go, Rust),
# AMD GPU gaming (Steam/Heroic), and optional desktop apps.
# Already pre-installed by Omarchy (not prompted): Google Chrome, Docker,
# LibreOffice, Alacritty, AMD Mesa/Vulkan drivers (and a Discord web app).
# ==============================================================================

pkg_add() {
    if command -v omarchy >/dev/null 2>&1; then
        omarchy pkg add "$@"
    else
        sudo pacman -S --needed --noconfirm "$@"
    fi
}

aur_add() {
    if command -v yay >/dev/null 2>&1; then
        yay -S --needed --noconfirm "$@"
    elif command -v paru >/dev/null 2>&1; then
        paru -S --needed --noconfirm "$@"
    else
        echo "Warning: neither yay nor paru found to install AUR package(s): $*"
        return 1
    fi
}

ask_yn() {
    local prompt="$1"
    local ans
    read -rp "$prompt (y/<anything else>): " ans
    [ "$ans" = "y" ]
}

DUALBOOT_CLOCK=0
echo ""
echo "[Windows Dual-Boot Setup]"
echo "  1) Sets hardware clock (RTC) to local time so Windows + Linux clocks don't jump."
echo "  2) Configures systemd-boot to remember the last booted OS (bootctl set-default @saved)."
ask_yn "Apply Windows dual-boot fixes (RTC clock + remember last OS)?" && DUALBOOT_CLOCK=1

GO_DEV=0
echo ""
echo "[Go (via Omarchy dev-env / mise)] Installs Go globally and updates automatically with 'omarchy update'."
ask_yn "Install Go dev environment?" && GO_DEV=1

RUST_DEV=0
echo ""
echo "[Rust (via Omarchy dev-env / rustup)] Installs clang + Rust via rustup (update manually with 'rustup update')."
ask_yn "Install Rust dev environment?" && RUST_DEV=1

STEAM=0
echo ""
echo "[Steam + Proton (AMD GPU)] Valve's storefront + Proton compatibility layer for Windows games."
echo "  Also installs 32-bit multilib & AMD Vulkan libs (lib32-vulkan-radeon). Covers ~90% of PC gaming."
ask_yn "Install Steam (via Omarchy gaming setup)?" && STEAM=1

HEROIC=0
echo ""
echo "[Heroic Games Launcher] Open-source launcher for Epic Games, GOG, and Amazon Prime Gaming."
echo "  Manages Wine/Proton per game automatically (no need for Lutris/manual Wine for these stores)."
ask_yn "Install Heroic Games Launcher?" && HEROIC=1

PROTONUP=0
echo ""
echo "[ProtonUp-Qt] Small GUI tool to download community GE-Proton builds (adds extra video codecs)."
echo "  Optional: only needed if a specific game has broken cutscenes or ProtonDB recommends GE-Proton."
ask_yn "Install ProtonUp-Qt?" && PROTONUP=1

# TODO: Switch from Omarchy's Discord web app to the native Discord client once
# Project Phoenix (Discord's Rust + GPUI desktop rewrite) ships publicly.
# Status / announcements:
#   - Discord CTO (Stanislav Vishnevskiy): https://x.com/svishnevskiy
#   - Discord Engineering Blog: https://discord.com/category/engineering
DISCORD=0
echo ""
echo "[Discord (native desktop app)] Omarchy already includes a Discord web app."
echo "  Only install the native app if you want native features like global Push-to-Talk."
ask_yn "Install native Discord desktop app?" && DISCORD=1

TELEGRAM=0
echo ""
ask_yn "Install Telegram Desktop?" && TELEGRAM=1

QBITTORRENT=0
echo ""
ask_yn "[DON'T INSTALL IN CORP DEVICES] Install qBittorrent?" && QBITTORRENT=1

PANDOC=0
echo ""
ask_yn "Install Pandoc?" && PANDOC=1

IMPRESSION=0
echo ""
echo "[Impression] Simple GTK GUI USB ISO flasher (pick ISO -> pick USB -> Flash; Arch equivalent of mintstick)."
ask_yn "Install Impression (USB ISO flasher)?" && IMPRESSION=1

PIPER=0
echo ""
echo "[Piper + libratbag] Open-source GUI for Logitech G mice (G203 DPI, buttons, polling rate, onboard memory)."
ask_yn "Install Piper + libratbag (Logitech mouse config)?" && PIPER=1

# --- Execute selected steps ---

if [ "$DUALBOOT_CLOCK" = 1 ]; then
    sudo timedatectl set-local-rtc 1 --adjust-system-clock
    if command -v bootctl >/dev/null 2>&1 && bootctl is-installed >/dev/null 2>&1; then
        sudo bootctl set-default @saved
    fi
fi

if [ "$GO_DEV" = 1 ]; then
    if command -v go >/dev/null 2>&1; then
        echo "Go is already installed: $(go version)"
    elif command -v omarchy >/dev/null 2>&1; then
        omarchy install dev-env go
    else
        pkg_add go
    fi
fi

if [ "$RUST_DEV" = 1 ]; then
    if command -v rustc >/dev/null 2>&1; then
        echo "Rust is already installed: $(rustc --version)"
    elif command -v omarchy >/dev/null 2>&1; then
        omarchy install dev-env rust
    else
        pkg_add clang
        bash -c "$(curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs)" -- -y
    fi

    # Install extra Rust components (matches scripts/installers/install_rust_tools.sh)
    [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
    if command -v rustup >/dev/null 2>&1; then
        rustup component add rust-docs
        rustup component add rust-analyzer
    fi
fi

if [ "$STEAM" = 1 ]; then
    echo "----- Checking AMD GPU -----"
    lspci | grep -iE 'VGA|3D|Display' || true

    # Prefer Omarchy's built-in Steam/gaming installer if exposed via CLI,
    # otherwise fall back to Arch packages + AMD 32-bit Vulkan drivers.
    if command -v omarchy-install-steam >/dev/null 2>&1; then
        omarchy-install-steam
    elif command -v omarchy >/dev/null 2>&1 && omarchy install steam --help >/dev/null 2>&1; then
        omarchy install steam
    else
        pkg_add steam lib32-vulkan-radeon vulkan-radeon
    fi
fi

if [ "$HEROIC" = 1 ]; then
    if command -v omarchy-install-heroic >/dev/null 2>&1; then
        omarchy-install-heroic
    else
        aur_add heroic-games-launcher-bin
    fi
fi

if [ "$PROTONUP" = 1 ]; then
    aur_add protonup-qt-bin
fi

if [ "$DISCORD" = 1 ]; then
    pkg_add discord
fi

if [ "$TELEGRAM" = 1 ]; then
    pkg_add telegram-desktop
fi

if [ "$QBITTORRENT" = 1 ]; then
    pkg_add qbittorrent
fi

if [ "$PANDOC" = 1 ]; then
    pkg_add pandoc-cli
fi

if [ "$IMPRESSION" = 1 ]; then
    pkg_add impression || aur_add impression
fi

if [ "$PIPER" = 1 ]; then
    pkg_add piper libratbag
    sudo systemctl enable --now ratbagd
fi

echo ""
echo "=========================================================================="
echo "Omarchy extra setup complete!"
echo "=========================================================================="
