#!/bin/bash
# matugen 生成 nvim 主题文件后：重新编译 NvChad 高亮缓存，并让开着的 nvim 按 chadrc 里的主题重新加载
nvim --headless "+lua require('base46').load_all_highlights()" +qa >/dev/null 2>&1
for s in "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0; do
  [ -S "$s" ] || continue
  timeout 2 nvim --server "$s" --remote-expr "execute('lua package.loaded.chadrc = nil; require(\"nvchad.themes.utils\").reload_theme(require(\"chadrc\").base46.theme)')" >/dev/null 2>&1 || true
done
exit 0
