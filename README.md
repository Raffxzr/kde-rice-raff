# KDE Plasma 6 Rice: Raff + Crimson Moon Dotfiles

Backup setup KDE Plasma 6 (CachyOS Wayland) beserta dotfiles terminal dan shell (`kitty`, `fastfetch`, `zsh`, `powerlevel10k`).

![Desktop Preview](Screenshot.png)

## Isi Tema & Komponen

### KDE Plasma Global Theme (`Raff`)
- **Global Theme:** `plasma/look-and-feel/Raff`
- **Plasma Style:** `plasma/desktoptheme/Utterly-Round`
- **Color Scheme:** `plasma/color-schemes/Nothing.colors`
- **Window Decoration (Aurorae):** `plasma/aurorae/themes/MacSequoia-Dark`
- **Custom Plasmoid:** `plasma/plasmoids/org.forgedRice.plasma.mediacontroller.improved`
- **Wallpaper:** `Wallpaper.png`
- **KDE & GTK Configs:** `config/` (`kdeglobals`, `kwinrc`, `plasmarc`, `plasmashellrc`, `plasma-org.kde.plasma.desktop-appletsrc`, `kcminputrc`, `kscreenlockerrc`, `gtk-3.0`, `gtk-4.0`, `.gtkrc-2.0`)

### Terminal & Shell Dotfiles (Crimson Moon)
- **Kitty:** `kitty.conf` -> `~/.config/kitty/kitty.conf`
- **Fastfetch:** `config.jsonc` & `logo.txt` -> `~/.config/fastfetch/`
- **Zsh:** `.zshrc` -> `~/.zshrc` (Oh My Zsh, `eza`, `bat`, syntax highlighting & autosuggestions)
- **Powerlevel10k:** `.p10k.zsh` -> `~/.p10k.zsh`

### Aset Eksternal (Di-install otomatis oleh `install.sh`)
Supaya ukuran repo tetap ringan, aset dan paket berikut otomatis dicek/di-install oleh `install.sh`:
- **Icon Theme:** `Gruvbox-Plus-Dark` ([SylEleuth/gruvbox-plus-icon-pack](https://github.com/SylEleuth/gruvbox-plus-icon-pack) / AUR `gruvbox-plus-icon-theme`)
- **Cursor Theme:** `Bibata-Modern-Ice` (`bibata-cursor-theme`)
- **Fonts:** `Adwaita Sans` (`adwaita-fonts`) dan `JetBrainsMono Nerd Font` (`ttf-jetbrains-mono-nerd`)
- **Terminal/Shell Tools & Plugins:** `kitty`, `fastfetch`, `zsh`, `eza`, `bat`, Oh My Zsh, `powerlevel10k`, `zsh-autosuggestions`, `zsh-syntax-highlighting`

## Cara Restore

```bash
chmod +x install.sh

# Preview dulu tanpa mengubah file apa pun
./install.sh --dry-run

# Restore semuanya: KDE Plasma + kitty + fastfetch + zsh + p10k (default)
./install.sh

# Restore KDE Plasma theme + config saja
./install.sh --plasma

# Restore dotfiles terminal/shell saja
./install.sh --dotfiles
```

File konfigurasi lama yang tertimpa otomatis di-backup ke `~/.config-backup-raff-<timestamp>`.
