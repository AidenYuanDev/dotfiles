#!/bin/bash
# matugen 生成 NvChad 主题后调用：重新编译 base46 缓存（新开的 nvim 生效），
# 再通知正在运行的 nvim 重新加载高亮（已开着的 nvim 也立即换色）
nvim --headless "+lua require('base46').load_all_highlights()" +qa >/dev/null 2>&1
for s in "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0; do
  [ -S "$s" ] || continue
  timeout 2 nvim --server "$s" --remote-expr "execute('lua require(\"base46\").load_all_highlights()')" >/dev/null 2>&1 || true
done
exit 0
