#!/bin/bash
# 分发器：按当前会话调用 x11/ 或 hyprland/ 下的 undo 脚本（Sunshine global_prep_cmd 指向这里）
dir=$(dirname "$(realpath "$0")")
if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && [ -d "$XDG_RUNTIME_DIR/hypr" ]; then
  # systemd 用户环境里的签名可能过期：取最新的 Hyprland 实例
  HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr" | head -1)
fi
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && [ -S "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock" ]; then
  export HYPRLAND_INSTANCE_SIGNATURE
  exec bash "$dir/hyprland/undo-command.sh"
else
  exec bash "$dir/x11/undo-command.sh"
fi
