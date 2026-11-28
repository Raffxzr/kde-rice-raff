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

## Cara Restore (Dari Awal Clone)

> Pastikan script dijalankan dari **sesi grafis KDE Plasma 6** (bukan TTY murni) supaya `plasma-apply-lookandfeel`, `qdbus6`, dan `systemctl --user` berjalan normal.

### 1. Siapkan Paket Dasar (Fresh Install CachyOS / Arch)

```bash
sudo pacman -Syu --needed git base-devel
```

*(Opsional: pasang `paru` atau `yay` jika ingin `Gruvbox-Plus-Dark` dipasang via AUR. Jika tidak ada AUR helper, `install.sh` otomatis meng-clone icon theme dari GitHub.)*

### 2. Clone Repository

```bash
git clone https://github.com/Raffxzr/kde-rice-raff.git
cd kde-rice-raff
```

*(Jika repo diset private, login GitHub CLI dulu dengan `gh auth login`, lalu jalankan `gh repo clone Raffxzr/kde-rice-raff && cd kde-rice-raff`.)*

### 3. Preview (Dry-Run)

```bash
chmod +x install.sh
./install.sh --dry-run
```

### 4. Jalankan Instalasi

```bash
# Restore semuanya: KDE Plasma + kitty + fastfetch + zsh + p10k (default)
./install.sh

# Restore KDE Plasma theme + config saja
./install.sh --plasma

# Restore dotfiles terminal/shell saja
./install.sh --dotfiles

# Skip instalasi paket/icon/cursor/font/plugin (offline atau sudah terpasang)
./install.sh --no-deps
```

Script otomatis mem-backup file konfigurasi lama yang tertimpa ke `~/.config-backup-raff-<timestamp>`, memasang dependency yang belum ada, mengganti placeholder `__HOME__` ke `$HOME`, menerapkan Global Theme `Raff`, dan me-reload `plasmashell` serta `KWin`.

### 5. Selesai Install

1. Ubah default shell ke `zsh` (jika masih memakai `bash`):
   ```bash
   chsh -s "$(which zsh)"
   ```
2. **Log out lalu log in ulang** (atau reboot) agar cursor `Bibata-Modern-Ice`, Window Decoration `MacSequoia-Dark`, GTK sync, dan shell baru aktif penuh.

### Catatan untuk Hardware Berbeda
- `config.jsonc` (`fastfetch`) memiliki entri disk `/mnt/sdb2` dan `/mnt/sdb3` serta baris custom GPU `Intel HD Graphics 4600 [Integrated]`; sesuaikan jika dipakai di perangkat lain.
- `config/kcminputrc` menyimpan pengaturan sensitivitas mouse/touchpad untuk perangkat asal (aman dibiarkan, atau ubah ulang lewat System Settings).
