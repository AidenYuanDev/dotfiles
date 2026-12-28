#!/bin/bash
# Copy the live config into this repo (one-way: $HOME / system -> repo).
# Nested git repos (.git) are never copied; theme repos are git submodules.

set -u

SOURCE_DIR="$HOME"
DEST_DIR="$(realpath "$(dirname "$0")")"

# Paths relative to $HOME
BACKUP_ITEMS=(
  ".config/alacritty"
  ".config/kitty"
  ".config/rofi"
  ".config/hypr"
  ".config/waybar"
  ".config/swaync/config.json"
  ".config/swaync/style.css"
  ".config/swaync/colors.css"
  ".config/matugen"
  ".config/gtk-3.0/settings.ini"
  ".config/gtk-3.0/gtk.css"
  ".config/gtk-4.0/settings.ini"
  ".config/gtk-4.0/gtk.css"
  ".config/systemd/user/hyprland-session.target"
  ".config/systemd/user/app-dev.lizardbyte.app.Sunshine.service.d"
  ".config/systemd/user/swaync.service.d"
  ".config/fcitx5/conf/classicui.conf"
  ".config/fontconfig/fonts.conf"
  ".config/scripts"
  ".config/ccstatusline"
  ".config/sunshine/sunshine.conf"
  ".config/sunshine/apps.json"
  ".local/share/fcitx5/themes"
  ".zshrc"
  ".zshenv"
  ".p10k.zsh"
)

# Absolute system paths, stored under etc/ in the repo (restore with sudo)
SYSTEM_ITEMS=(
  "/etc/udev/rules.d/61-nvidia-dgpu-symlink.rules"
  "/etc/sddm.conf.d/autologin.conf"
)

# Submodules inside synced dirs: leave them to git, don't copy over them
EXCLUDES=(
  --exclude=.git
  --exclude=alacritty-theme
)

copy() {
  local src="$1" dest="$2" label="$3"
  if [ ! -e "$src" ]; then
    echo "  ⚠ Not found: $label"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if [ -d "$src" ]; then
    rsync -a --delete "${EXCLUDES[@]}" "$src/" "$dest/"
  else
    rsync -a "$src" "$dest"
  fi
  echo "  ✓ Copying: $label"
}

for item in "${BACKUP_ITEMS[@]}"; do
  copy "$SOURCE_DIR/$item" "$DEST_DIR/$item" "$item"
done

for item in "${SYSTEM_ITEMS[@]}"; do
  copy "$item" "$DEST_DIR${item}" "$item"
done

# Firefox user.js (hardware video decoding); the profile dir name is random
userjs=$(ls "$SOURCE_DIR"/.mozilla/firefox/*/user.js 2>/dev/null | head -n 1)
if [ -n "$userjs" ]; then
  copy "$userjs" "$DEST_DIR/.mozilla/firefox/user.js" ".mozilla/firefox/<profile>/user.js"
else
  echo "  ⚠ Not found: .mozilla/firefox/<profile>/user.js"
fi

echo ""
echo "✓ Done!"
