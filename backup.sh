
#!/usr/bin/env bash

set -euo pipefail

REPO="$HOME/JLIX-dotfiles"

mkdir -p "$REPO"/{dotfiles,packages,system,assets,home}

sudo -v

backup() {
    local source="$1"
    local destination="$2"

    if [[ -e "$source" ]]; then
        mkdir -p "$destination"
        cp -a "$source" "$destination/"
        echo "[OK] $source"
    fi
}

system_backup() {
    local source="$1"
    local destination="$2"

    if sudo test -e "$source"; then
        mkdir -p "$destination"
        sudo cp -a "$source" "$destination/"
        echo "[OK] $source"
    fi
}

# ==========================================
# INSTALLED APPLICATIONS
# ==========================================

echo "Backing up applications..."

pacman -Qqen > "$REPO/packages/pacman.txt"
pacman -Qqem > "$REPO/packages/aur.txt"
pacman -Q > "$REPO/packages/all-packages.txt"

if command -v flatpak >/dev/null; then
    flatpak list --app --columns=application \
        > "$REPO/packages/flatpak.txt"

    flatpak remotes --columns=name,url \
        > "$REPO/packages/flatpak-remotes.txt"
fi

# ==========================================
# DESKTOP CONFIGURATIONS
# ==========================================

echo "Backing up desktop configurations..."

CONFIGS=(
    hypr
    quickshell
    kitty
    fish
    fastfetch
    gtk-2.0
    gtk-3.0
    gtk-4.0
    qt5ct
    qt6ct
    Kvantum
    rofi
    wofi
    waybar
    wlogout
    swaync
    foot
    btop
    matugen
    nwg-look
    starship.toml
    mimeapps.list
    user-dirs.dirs
    environment.d
    autostart
    systemd/user
)

for config in "${CONFIGS[@]}"; do
    backup "$HOME/.config/$config" \
        "$REPO/dotfiles/$(dirname "$config")"
done

# ==========================================
# HOME CONFIGURATIONS
# ==========================================

echo "Backing up home configurations..."

for file in \
    .bashrc \
    .bash_profile \
    .zshrc \
    .profile \
    .vimrc \
    .Xresources \
    .gtkrc-2.0
do
    backup "$HOME/$file" "$REPO/home"
done

# ==========================================
# CUSTOM SCRIPTS AND ASSETS
# ==========================================

echo "Backing up scripts and assets..."

backup "$HOME/.local/bin" "$REPO/assets"
backup "$HOME/.local/share/fonts" "$REPO/assets"
backup "$HOME/.local/share/icons" "$REPO/assets"
backup "$HOME/.local/share/themes" "$REPO/assets"
backup "$HOME/.local/share/wallpapers" "$REPO/assets"
backup "$HOME/.local/share/applications" "$REPO/assets"

backup "$HOME/Pictures/Wallpapers" "$REPO/assets/pictures"
backup "$HOME/Pictures/wallpapers" "$REPO/assets/pictures"
backup "$HOME/.wallpapers" "$REPO/assets"
backup "$HOME/.themes" "$REPO/assets"
backup "$HOME/.icons" "$REPO/assets"

# ==========================================
# GRUB BOOTLOADER
# ==========================================

echo "Backing up GRUB..."

system_backup /etc/default/grub "$REPO/system/grub"
system_backup /etc/grub.d "$REPO/system/grub"
system_backup /boot/grub/themes "$REPO/system/grub"

# ==========================================
# SDDM LOGIN SCREEN
# ==========================================

echo "Backing up SDDM..."

system_backup /etc/sddm.conf "$REPO/system/sddm"
system_backup /etc/sddm.conf.d "$REPO/system/sddm"
system_backup /usr/share/sddm/themes "$REPO/system/sddm"

# ==========================================
# SYSTEM CONFIGURATIONS
# ==========================================

echo "Backing up system configurations..."

system_backup /etc/pacman.conf "$REPO/system/etc"
system_backup /etc/mkinitcpio.conf "$REPO/system/etc"
system_backup /etc/mkinitcpio.conf.d "$REPO/system/etc"
system_backup /etc/modprobe.d "$REPO/system/etc"
system_backup /etc/modules-load.d "$REPO/system/etc"
system_backup /etc/udev/rules.d "$REPO/system/etc/udev"
system_backup /etc/systemd/system "$REPO/system/systemd"
system_backup /usr/local/bin "$REPO/system/usr-local"
system_backup /etc/fstab "$REPO/system/etc"

# ==========================================
# SYSTEM SERVICES AND INFORMATION
# ==========================================

echo "Backing up services..."

systemctl list-unit-files --state=enabled \
    > "$REPO/system/services.txt"

systemctl --user list-unit-files --state=enabled \
    > "$REPO/system/user-services.txt"

lsblk -f > "$REPO/system/disks.txt"

uname -a > "$REPO/system/kernel.txt"

if command -v efibootmgr >/dev/null; then
    sudo efibootmgr -v > "$REPO/system/boot-entries.txt"
fi

# ==========================================
# GITHUB SAFETY
# ==========================================

sudo chown -R "$(id -u):$(id -g)" "$REPO"

if [[ ! -f "$REPO/.gitignore" ]]; then
    cat > "$REPO/.gitignore" <<'EOF'
.env
.env.*
*.key
*.pem
*.log
*.db
*.sqlite
*.sqlite3
*.token
**/.ssh/
**/.gnupg/
**/Cache/
**/cache/
**/node_modules/
**/__pycache__/
**/fish_history
**/fish_variables
**/secrets/
**/credentials/
EOF
fi

# Include this backup script
cp "$0" "$REPO/backup.sh"

# Initialize Git
if [[ ! -d "$REPO/.git" ]]; then
    git -C "$REPO" init -b main
fi

echo ""
echo "=========================================="
echo "       JLIX BACKUP COMPLETED"
echo "=========================================="
echo ""
echo "Location: $REPO"
echo "Backup size: $(du -sh "$REPO" | cut -f1)"
echo ""
echo "Review files for secrets before uploading."
echo "No files have been pushed automatically."
