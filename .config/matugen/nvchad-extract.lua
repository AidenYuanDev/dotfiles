-- 由 theme.sh 调用：读出 NvChad（base46）某个主题的颜色，写成 json
-- 环境变量：THEME_NAME 主题名，OUT 输出文件
local ok, t = pcall(require, "base46.themes." .. vim.env.THEME_NAME)
local f = assert(io.open(vim.env.OUT, "w"))
f:write(ok and vim.json.encode({ base_30 = t.base_30, base_16 = t.base_16, type = t.type }) or "{}")
f:close()
