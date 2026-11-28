#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    echo "Error: Do not run install.sh as root. Run as your normal user." >&2
    exit 1
fi

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-raff-$(date +%Y%m%d-%H%M%S)"
BACKUP_CREATED=0

MODE="all"
INSTALL_DEPS=1
DRY_RUN=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Options:
  --all        Install both KDE Plasma rice and terminal/shell dotfiles (default)
  --plasma     Install KDE Plasma Global Theme (Raff), styles, widget, wallpaper, and KDE/GTK configs only
  --dotfiles   Install terminal & shell dotfiles only (kitty, fastfetch, zsh, p10k)
  --no-deps    Skip installing missing packages, icons, cursors, fonts, and zsh plugins
  --dry-run    Print actions without modifying any files
  -h, --help   Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --all)
            MODE="all"
            shift
            ;;
        --plasma)
            MODE="plasma"
            shift
            ;;
        --dotfiles)
            MODE="dotfiles"
            shift
            ;;
        --no-deps)
            INSTALL_DEPS=0
            shift
            ;;
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

log() {
    printf '[raff-setup] %s\n' "$*"
}

run_cmd() {
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

backup_path() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
        if [[ $DRY_RUN -eq 1 ]]; then
            printf '[dry-run] backup %s -> %s/\n' "$target" "$BACKUP_DIR"
            return
        fi
        if [[ $BACKUP_CREATED -eq 0 ]]; then
            mkdir -p "$BACKUP_DIR"
            BACKUP_CREATED=1
        fi
        local rel="${target#"$HOME"/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$target" "$BACKUP_DIR/$rel"
    fi
}

copy_with_home() {
    local src="$1"
    local dst="$2"
    backup_path "$dst"
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] install %s -> %s (expanding __HOME__)\n' "$src" "$dst"
        return
    fi
    mkdir -p "$(dirname "$dst")"
    sed "s|__HOME__|$HOME|g" "$src" > "$dst"
}

copy_file() {
    local src="$1"
    local dst="$2"
    backup_path "$dst"
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] copy %s -> %s\n' "$src" "$dst"
        return
    fi
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
}

copy_dir() {
    local src="$1"
    local dst="$2"
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] sync dir %s -> %s\n' "$src" "$dst"
        return
    fi
    mkdir -p "$dst"
    cp -a "$src"/. "$dst"/
}

find_aur_helper() {
    if command -v paru >/dev/null 2>&1; then
        echo "paru"
    elif command -v yay >/dev/null 2>&1; then
        echo "yay"
    else
        echo ""
    fi
}

find_qdbus() {
    for bin in qdbus6 qdbus-qt6 qdbus; do
        if command -v "$bin" >/dev/null 2>&1; then
            echo "$bin"
            return
        fi
    done
    echo ""
}

install_plasma_dependencies() {
    local aur_helper
    aur_helper="$(find_aur_helper)"

    # 1. Adwaita Sans font (used on top-bar clock)
    if ! fc-list : family | grep -i "Adwaita Sans" >/dev/null 2>&1; then
        if command -v pacman >/dev/null 2>&1; then
            log "Installing adwaita-fonts..."
            run_cmd sudo pacman -S --needed --noconfirm adwaita-fonts
        else
            log "Warning: 'Adwaita Sans' font not found. Install 'adwaita-fonts' using your distro package manager."
        fi
    else
        log "Font 'Adwaita Sans' already installed."
    fi

    # 2. Bibata-Modern-Ice cursor theme
    if [[ ! -d "$HOME/.icons/Bibata-Modern-Ice" && ! -d "$HOME/.local/share/icons/Bibata-Modern-Ice" && ! -d "/usr/share/icons/Bibata-Modern-Ice" ]]; then
        if command -v pacman >/dev/null 2>&1 && pacman -Si bibata-cursor-theme >/dev/null 2>&1; then
            log "Installing bibata-cursor-theme via pacman..."
            run_cmd sudo pacman -S --needed --noconfirm bibata-cursor-theme
        elif [[ -n "$aur_helper" ]]; then
            log "Installing bibata-cursor-theme via $aur_helper..."
            run_cmd "$aur_helper" -S --needed --noconfirm bibata-cursor-theme
        else
            log "Warning: Bibata-Modern-Ice cursor not found. Install 'bibata-cursor-theme' manually or via System Settings."
        fi
    else
        log "Cursor theme 'Bibata-Modern-Ice' already present."
    fi

    # 3. Gruvbox-Plus-Dark icon theme
    if [[ ! -d "$HOME/.local/share/icons/Gruvbox-Plus-Dark" && ! -d "/usr/share/icons/Gruvbox-Plus-Dark" ]]; then
        if [[ -n "$aur_helper" ]]; then
            log "Installing gruvbox-plus-icon-theme via $aur_helper..."
            run_cmd "$aur_helper" -S --needed --noconfirm gruvbox-plus-icon-theme
        elif command -v git >/dev/null 2>&1; then
            log "Cloning Gruvbox-Plus-Dark from GitHub..."
            if [[ $DRY_RUN -eq 1 ]]; then
                printf '[dry-run] git clone --depth=1 https://github.com/SylEleuth/gruvbox-plus-icon-pack.git -> ~/.local/share/icons/Gruvbox-Plus-Dark\n'
            else
                local tmp_dir
                tmp_dir="$(mktemp -d)"
                git clone --depth=1 https://github.com/SylEleuth/gruvbox-plus-icon-pack.git "$tmp_dir/gruvbox-plus"
                local found_dir
                found_dir="$(find "$tmp_dir/gruvbox-plus" -maxdepth 2 -type d -name "Gruvbox-Plus-Dark" | head -n 1)"
                if [[ -n "$found_dir" ]]; then
                    mkdir -p "$HOME/.local/share/icons"
                    cp -a "$found_dir" "$HOME/.local/share/icons/Gruvbox-Plus-Dark"
                else
                    log "Warning: Could not find Gruvbox-Plus-Dark inside cloned repository."
                fi
                rm -rf "$tmp_dir"
            fi
        else
            log "Warning: Gruvbox-Plus-Dark not found. Install from https://github.com/SylEleuth/gruvbox-plus-icon-pack"
        fi
    else
        log "Icon theme 'Gruvbox-Plus-Dark' already present."
    fi
}

install_dotfiles_dependencies() {
    local missing_pkgs=()
    for pkg in kitty fastfetch zsh eza bat; do
        if ! command -v "$pkg" >/dev/null 2>&1; then
            missing_pkgs+=("$pkg")
        fi
    done

    if ! fc-list : family | grep -i "JetBrainsMono Nerd Font" >/dev/null 2>&1; then
        missing_pkgs+=("ttf-jetbrains-mono-nerd")
    else
        log "Font 'JetBrainsMono Nerd Font' already installed."
    fi

    if [[ ${#missing_pkgs[@]} -gt 0 ]]; then
        if command -v pacman >/dev/null 2>&1; then
            log "Installing terminal/shell packages: ${missing_pkgs[*]}..."
            run_cmd sudo pacman -S --needed --noconfirm "${missing_pkgs[@]}"
        else
            log "Warning: Missing terminal/shell packages (${missing_pkgs[*]}). Install them with your distro package manager."
        fi
    else
        log "Terminal & shell packages (kitty, fastfetch, zsh, eza, bat) already installed."
    fi

    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        if command -v git >/dev/null 2>&1; then
            log "Installing Oh My Zsh..."
            run_cmd git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
        else
            log "Warning: git not found; cannot install Oh My Zsh."
        fi
    else
        log "Oh My Zsh already present."
    fi

    local zsh_custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

    if [[ ! -d "$zsh_custom/themes/powerlevel10k" ]]; then
        if command -v git >/dev/null 2>&1; then
            log "Installing Powerlevel10k theme..."
            run_cmd git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$zsh_custom/themes/powerlevel10k"
        fi
    else
        log "Powerlevel10k theme already present."
    fi

    if [[ ! -d "$HOME/.oh-my-zsh/plugins/zsh-autosuggestions" && ! -d "$zsh_custom/plugins/zsh-autosuggestions" ]]; then
        if command -v git >/dev/null 2>&1; then
            log "Installing zsh-autosuggestions plugin..."
            run_cmd git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$zsh_custom/plugins/zsh-autosuggestions"
        fi
    else
        log "Plugin 'zsh-autosuggestions' already present."
    fi

    if [[ ! -d "$HOME/.oh-my-zsh/plugins/zsh-syntax-highlighting" && ! -d "$zsh_custom/plugins/zsh-syntax-highlighting" ]]; then
        if command -v git >/dev/null 2>&1; then
            log "Installing zsh-syntax-highlighting plugin..."
            run_cmd git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$zsh_custom/plugins/zsh-syntax-highlighting"
        fi
    else
        log "Plugin 'zsh-syntax-highlighting' already present."
    fi
}

install_plasma() {
    log "Installing KDE Plasma themes, widgets, and wallpaper..."

    copy_file "$REPO_DIR/Wallpaper.png" "$HOME/.local/share/wallpapers/Wallpaper.png"

    copy_dir "$REPO_DIR/plasma/look-and-feel/Raff" "$HOME/.local/share/plasma/look-and-feel/Raff"
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '[dry-run] expand __HOME__ in %s\n' "$HOME/.local/share/plasma/look-and-feel/Raff/contents/layouts/org.kde.plasma.desktop-layout.js"
    else
        sed -i "s|__HOME__|$HOME|g" "$HOME/.local/share/plasma/look-and-feel/Raff/contents/layouts/org.kde.plasma.desktop-layout.js"
    fi

    copy_dir "$REPO_DIR/plasma/desktoptheme/Utterly-Round" "$HOME/.local/share/plasma/desktoptheme/Utterly-Round"
    copy_dir "$REPO_DIR/plasma/plasmoids/org.forgedRice.plasma.mediacontroller.improved" "$HOME/.local/share/plasma/plasmoids/org.forgedRice.plasma.mediacontroller.improved"
    copy_file "$REPO_DIR/plasma/color-schemes/Nothing.colors" "$HOME/.local/share/color-schemes/Nothing.colors"
    copy_dir "$REPO_DIR/plasma/aurorae/themes/MacSequoia-Dark" "$HOME/.local/share/aurorae/themes/MacSequoia-Dark"

    if command -v plasma-apply-lookandfeel >/dev/null 2>&1 && [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
        log "Applying Global Theme 'Raff'..."
        run_cmd plasma-apply-lookandfeel -a Raff --resetLayout || log "Warning: plasma-apply-lookandfeel returned non-zero; continuing with config restore."
    else
        log "Skipping plasma-apply-lookandfeel (no active graphical session or tool missing)."
    fi

    local plasmashell_was_active=0
    if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet plasma-plasmashell.service 2>/dev/null; then
        plasmashell_was_active=1
        log "Stopping plasmashell temporarily before writing panel configs..."
        run_cmd systemctl --user stop plasma-plasmashell.service
    fi

    log "Restoring KDE and GTK configuration files..."
    copy_file "$REPO_DIR/config/kdeglobals" "$HOME/.config/kdeglobals"
    copy_file "$REPO_DIR/config/kwinrc" "$HOME/.config/kwinrc"
    copy_file "$REPO_DIR/config/kcminputrc" "$HOME/.config/kcminputrc"
    copy_with_home "$REPO_DIR/config/plasmarc" "$HOME/.config/plasmarc"
    copy_file "$REPO_DIR/config/plasmashellrc" "$HOME/.config/plasmashellrc"
    copy_with_home "$REPO_DIR/config/plasma-org.kde.plasma.desktop-appletsrc" "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
    copy_with_home "$REPO_DIR/config/kscreenlockerrc" "$HOME/.config/kscreenlockerrc"

    copy_dir "$REPO_DIR/config/gtk-3.0" "$HOME/.config/gtk-3.0"
    copy_dir "$REPO_DIR/config/gtk-4.0" "$HOME/.config/gtk-4.0"
    copy_file "$REPO_DIR/config/.gtkrc-2.0" "$HOME/.gtkrc-2.0"

    if [[ $plasmashell_was_active -eq 1 ]]; then
        log "Restarting plasmashell..."
        run_cmd systemctl --user start plasma-plasmashell.service
    fi

    local qdbus_bin
    qdbus_bin="$(find_qdbus)"
    if [[ -n "$qdbus_bin" && -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
        log "Reloading KWin configuration..."
        run_cmd "$qdbus_bin" org.kde.KWin /KWin reconfigure || true
    fi

    if command -v kbuildsycoca6 >/dev/null 2>&1; then
        run_cmd kbuildsycoca6 --noincremental || true
    fi
}

install_dotfiles() {
    log "Installing terminal and shell dotfiles..."
    copy_file "$REPO_DIR/kitty.conf" "$HOME/.config/kitty/kitty.conf"
    copy_file "$REPO_DIR/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    copy_file "$REPO_DIR/logo.txt" "$HOME/.config/fastfetch/logo.txt"
    copy_file "$REPO_DIR/.zshrc" "$HOME/.zshrc"
    copy_file "$REPO_DIR/.p10k.zsh" "$HOME/.p10k.zsh"
}

if [[ "$MODE" == "plasma" || "$MODE" == "all" ]]; then
    if [[ $INSTALL_DEPS -eq 1 ]]; then
        install_plasma_dependencies
    fi
    install_plasma
fi

if [[ "$MODE" == "dotfiles" || "$MODE" == "all" ]]; then
    if [[ $INSTALL_DEPS -eq 1 ]]; then
        install_dotfiles_dependencies
    fi
    install_dotfiles
fi

if [[ $BACKUP_CREATED -eq 1 ]]; then
    log "Previous files backed up to: $BACKUP_DIR"
fi

log "Done! Log out and log back in (or run 'exec zsh') if any changes need a fresh session."
