#!/bin/bash
# ============================================================
# Resolution settings
# ============================================================
xrandr --output DP-2 --mode 2560x1600 --rate 240 --primary
bspc monitor DP-2 -d I II III IV V VI VII VIII IX X

# ============================================================
# Close all windows on the current monitor
# ============================================================
for node in $(bspc query -N -m DP-0); do
  bspc node "$node" --close
done
# xrandr --output DP-0 --off
# Move DP-0 off DP-2 (not even touching corners) so rofi/primary logic sees DP-2 alone
# and the pointer can't wander onto it. Do it before --remove: the RandR change makes bspwm re-add DP-0.
xrandr --output DP-0 --pos 2561x1601
bspc monitor DP-0 --remove

# ============================================================
# Keyboard lighting settings
# ============================================================
asusctl leds set off

# ===========================================================
# Wallpaper settings
# ============================================================
# DP-0 stays on (only removed from bspc) and overlaps DP-2 at +0+0, so the X root may not match DP-2.
# Pre-scale to DP-2's size (crop instead of stretching 16:9 onto 16:10) and tile from 0,0.
read -r dw dh < <(xrandr --query | grep "^DP-2" | grep -oP '\d+x\d+(?=\+\d+\+\d+)' | tr 'x' ' ')
wp=/tmp/sunshine-wallpaper.png
magick ~/Pictures/wallpaper/girl_glance_wreath_887235_300x168.jpg \
  -resize "${dw}x${dh}^" -gravity center -extent "${dw}x${dh}" "$wp"
feh --no-xinerama --bg-tile "$wp"

# ===========================================================
# Mouse movement settings
# ============================================================
read -r w h x y < <(xrandr --query | grep "^DP-2" | grep -oP '\d+x\d+\+\d+\+\d+' | tr 'x+' ' ')
xdotool mousemove $((x + w / 2)) $((y + h / 2))

# ============================================================
# Polybar settings
# ============================================================
sh ~/.config/polybar/launch.sh &

# ============================================================
# Lock screen
# ============================================================
sh /home/aiden/.config/sxhkd/scripts/lockscreen.sh
