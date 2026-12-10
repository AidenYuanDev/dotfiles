#!/bin/bash
# ============================================================
# Resolution settings
# ============================================================
xrandr --output DP-0 --mode ${SUNSHINE_CLIENT_WIDTH}x${SUNSHINE_CLIENT_HEIGHT} --rate ${SUNSHINE_CLIENT_FPS} --pos 0x0 --primary
bspc monitor DP-0 -d I II III IV V VI VII VIII IX X

# No scaling at 1080p and below (Xft.dpi 120 from ~/.Xresources is restored in undo)
# if [ "${SUNSHINE_CLIENT_HEIGHT}" -le 1080 ]; then
#   echo "Xft.dpi: 96" | xrdb -merge
# fi

# ============================================================
# Close all windows on the current monitor
# ============================================================
for node in $(bspc query -N -m DP-2); do
  bspc node "$node" --close
done
# xrandr --output DP-2 --off
# Move DP-2 off DP-0 (not even touching corners) instead of turning it off, so the screens don't overlap
# and the pointer can't wander onto it. Do it before --remove: the RandR change makes bspwm re-add DP-2.
xrandr --output DP-2 --pos $((SUNSHINE_CLIENT_WIDTH + 1))x$((SUNSHINE_CLIENT_HEIGHT + 1))
bspc monitor DP-2 --remove

# ============================================================
# Keyboard lighting settings
# ============================================================
asusctl leds set off

# ===========================================================
# Wallpaper settings
# ============================================================
# DP-0 and DP-2 no longer overlap, so let feh fill each screen on its own.
feh --bg-fill ~/Pictures/wallpaper/girl_glance_wreath_887235_300x168.jpg

# ===========================================================
# Mouse movement settings
# ============================================================
read -r w h x y < <(xrandr --query | grep "^DP-0" | grep -oP '\d+x\d+\+\d+\+\d+' | tr 'x+' ' ')
xdotool mousemove $((x + w / 2)) $((y + h / 2))

# ============================================================
# Polybar settings
# ============================================================
sh ~/.config/polybar/launch.sh &
