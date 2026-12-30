#!/bin/bash
# 开关控制中心（Super+N、点击状态栏的通知图标）
# 按钮文字是写死在配置里的，所以打开前先刷新电量；关闭时不刷新，免得重载打断面板
open=$(busctl --user call org.erikreider.swaync.cc /org/erikreider/swaync/cc org.erikreider.swaync.cc GetVisibility 2>/dev/null)
[ "$open" = "b true" ] || ~/.config/scripts/swaync-layout.sh >/dev/null
exec swaync-client -t -sw
