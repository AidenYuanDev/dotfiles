#!/bin/bash
# ============================================================
# Lock screen
# ============================================================
# Let i3lock fill each output itself (--fill), so the wallpaper follows RandR changes made while locked
# (e.g. Sunshine's do-command rearranging outputs on connect). This relies on outputs never overlapping.
# The indicator is only drawn on xinerama screen 0, which RandR always assigns to the primary output.
wall=~/Pictures/wallpaper/girl_glance_wreath_887235_300x168.jpg
img=/tmp/lockscreen-wall.png

# i3lock wants a PNG; only re-convert when the wallpaper changes.
if [ ! -f "$img" ] || [ "$wall" -nt "$img" ]; then
  magick "$wall" -depth 8 "$img"
fi

i3lock -i "$img" --fill -S 0
