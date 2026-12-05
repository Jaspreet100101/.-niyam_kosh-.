
#!/usr/bin/env bash

set -euo pipefail

REPO="$HOME/JLIX-dotfiles"
BACKUP="$HOME/JLIX-before-restore-$(date +%Y%m%d-%H%M%S)"

sudo -v

mkdir -p "$BACKUP"

restore() {
    local source="$1"
    local destination="$2"

    if [[ -d "$source" ]]; then
        mkdir -p "$destination"
        cp -a "$source/." "$destination/"
        echo "[OK] $destination"
    fi
}

# ==========================================
# BACKUP EXISTING CONFIGURATION
# ==========================================

echo "Saving existing configurations..."

if [[ -d "$HOME/.config" ]]; then
    cp -a "$HOME/.config" "$BACKUP/"
fi

# ==========================================
# INSTALL NATIVE PACKAGES
# ==========================================

echo "Installing Pacman packages..."

sudo pacman -Syu --needed

if [[ -s "$REPO/packages/pacman.txt" ]]; then
    while IFS= read -r package; do
        if pacman -Si "$package" >/dev/null 2>&1; then
            sudo pacman -S --needed --noconfirm "$package" ||
                echo "[FAILED] $package"
        else
            echo "[UNAVAILABLE] $package"
        fi
    done < "$REPO/packages/pacman.txt"
fi

# ==========================================
# INSTALL AUR PACKAGES
# ==========================================

echo "Installing AUR packages..."

if [[ -s "$REPO/packages/aur.txt" ]]; then

    if ! command -v yay >/dev/null; then
        sudo pacman -S --needed git base-devel

        TEMP_DIR=$(mktemp -d)

        git clone https://aur.archlinux.org/yay.git \
            "$TEMP_DIR/yay"

        (
            cd "$TEMP_DIR/yay"
            makepkg -si
        )

        rm -rf "$TEMP_DIR"
    fi

    while IFS= read -r package; do
        yay -S --needed "$package" ||
            echo "[FAILED] $package"
    done < "$REPO/packages/aur.txt"
fi

# ==========================================
# RESTORE DESKTOP CONFIGURATIONS
# ==========================================

echo "Restoring desktop configurations..."

restore "$REPO/dotfiles" "$HOME/.config"

# ==========================================
# RESTORE HOME CONFIGURATIONS
# ==========================================

echo "Restoring home configurations..."

if [[ -d "$REPO/home" ]]; then
    mkdir -p "$BACKUP/home"

    for file in "$REPO/home"/.[!.]*; do
        [[ -e "$file" ]] || continue

        name=$(basename "$file")

        if [[ -e "$HOME/$name" ]]; then
            cp -a "$HOME/$name" "$BACKUP/home/"
        fi

        cp -a "$file" "$HOME/"
    done
fi

# ==========================================
# RESTORE CUSTOM ASSETS
# ==========================================

echo "Restoring fonts, icons and scripts..."

restore "$REPO/assets/bin" \
    "$HOME/.local/bin"

restore "$REPO/assets/fonts" \
    "$HOME/.local/share/fonts"

restore "$REPO/assets/icons" \
    "$HOME/.local/share/icons"

restore "$REPO/assets/themes" \
    "$HOME/.local/share/themes"

restore "$REPO/assets/wallpapers" \
    "$HOME/.local/share/wallpapers"

restore "$REPO/assets/applications" \
    "$HOME/.local/share/applications"

restore "$REPO/assets/pictures" \
    "$HOME/Pictures"

restore "$REPO/assets/.wallpapers" \
    "$HOME/.wallpapers"

restore "$REPO/assets/.themes" \
    "$HOME/.themes"

restore "$REPO/assets/.icons" \
    "$HOME/.icons"

fc-cache -f

# ==========================================
# RESTORE FLATPAK APPLICATIONS
# ==========================================

if [[ -s "$REPO/packages/flatpak.txt" ]]; then

    sudo pacman -S --needed flatpak

    if [[ -f "$REPO/packages/flatpak-remotes.txt" ]]; then
        while read -r name url; do
            [[ "$url" == http* ]] || continue

            flatpak remote-add --user \
                --if-not-exists "$name" "$url"

        done < "$REPO/packages/flatpak-remotes.txt"
    fi

    while IFS= read -r app; do
        flatpak install --user -y "$app" ||
            echo "[FAILED] $app"
    done < "$REPO/packages/flatpak.txt"
fi

# ==========================================
# RESTORE SDDM
# ==========================================

echo "Restoring SDDM..."

if [[ -d "$REPO/system/sddm/themes" ]]; then
    sudo mkdir -p /usr/share/sddm/themes

    sudo cp -a "$REPO/system/sddm/themes/." \
        /usr/share/sddm/themes/

    sudo chown -R root:root /usr/share/sddm/themes
fi

if [[ -f "$REPO/system/sddm/sddm.conf" ]]; then
    sudo install -m 644 \
        "$REPO/system/sddm/sddm.conf" \
        /etc/sddm.conf
fi

if [[ -d "$REPO/system/sddm/sddm.conf.d" ]]; then
    sudo mkdir -p /etc/sddm.conf.d

    sudo cp -a "$REPO/system/sddm/sddm.conf.d/." \
        /etc/sddm.conf.d/

    sudo chown -R root:root /etc/sddm.conf.d
fi

# ==========================================
# RESTORE GRUB THEMES
# ==========================================

echo "Restoring GRUB themes..."

if [[ -d "$REPO/system/grub/themes" ]] &&
   [[ -d /boot/grub ]]; then

    sudo mkdir -p /boot/grub/themes

    sudo cp -a "$REPO/system/grub/themes/." \
        /boot/grub/themes/

    sudo chown -R root:root /boot/grub/themes
fi

# ==========================================
# RELOAD USER SERVICES
# ==========================================

systemctl --user daemon-reload || true

echo ""
echo "=========================================="
echo "       JLIX RESTORATION COMPLETED"
echo "=========================================="
echo ""
echo "Previous desktop configs: $BACKUP"
echo ""
echo "Review failed packages and hardware settings."
echo "Review GRUB and system services manually."
echo "Reboot after completing the remaining setup."
