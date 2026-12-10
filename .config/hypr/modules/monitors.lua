-- 串流中（Sunshine do-command 写了状态文件）：只用 headless 输出 SUNSHINE，关掉内屏；缩放由 do-command 按客户端分辨率算好
local f = io.open((os.getenv("XDG_RUNTIME_DIR") or "/run/user/1000") .. "/hypr-sunshine-mode", "r")
local line = f and f:read("l")
if f then f:close() end
-- 格式 "WxH@FPS SCALE"；旧格式没有 SCALE 时用 1.25
local stream_mode, stream_scale = (line or ""):match("^(%S+)%s*(%S*)")
stream_scale = tonumber(stream_scale) or 1.25

if stream_mode and stream_mode ~= "" then
    hl.monitor({ output = "SUNSHINE", mode = stream_mode, position = "0x0", scale = stream_scale })
    hl.monitor({ output = "eDP-1", disabled = true })
else
    -- 内屏（X 下叫 DP-2）
    hl.monitor({ output = "eDP-1", mode = "2560x1600@240", position = "0x0", scale = 1.25 })
end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
