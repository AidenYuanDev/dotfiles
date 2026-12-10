#!/bin/sh
# Lutris pre-launch / post-exit: stop picom while a game runs, restore it afterwards.
# Lutris runs these hooks with the game's env (PRIME offload vars, runtime
# LD_LIBRARY_PATH, ...). picom must not inherit them or GLX vsync breaks → tearing.
case "$1" in
  stop)  pkill -x picom ;;
  start)
    pgrep -x picom >/dev/null && exit 0
    env -i \
      HOME="$HOME" USER="$USER" PATH="/usr/local/bin:/usr/bin:/bin" \
      DISPLAY="${DISPLAY:-:0}" XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}" \
      XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}" \
      DBUS_SESSION_BUS_ADDRESS="$DBUS_SESSION_BUS_ADDRESS" \
      LANG="${LANG:-C.UTF-8}" \
      setsid -f picom --config "$HOME/.config/picom/picom.conf" >/dev/null 2>&1
    ;;
esac
exit 0
