-- 串流中（Sunshine do-command 写了状态文件）：只用 headless 输出 SUNSHINE，关掉内屏
local f = io.open((os.getenv("XDG_RUNTIME_DIR") or "/run/user/1000") .. "/hypr-sunshine-mode", "r")
local stream_mode = f and f:read("l")
if f then f:close() end

if stream_mode and stream_mode ~= "" then
    hl.monitor({ output = "SUNSHINE", mode = stream_mode, position = "0x0", scale = 1.25 })
    hl.monitor({ output = "eDP-1", disabled = true })
else
    -- 内屏（X 下叫 DP-2）
    hl.monitor({ output = "eDP-1", mode = "2560x1600@240", position = "0x0", scale = 1.25 })
end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
