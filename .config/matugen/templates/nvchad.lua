-- 由 matugen 生成，勿手改；改 ~/.config/matugen/templates/nvchad.lua
-- 与桌面、kitty 用同一份配色（入口：~/.config/scripts/theme.sh）
local M = {}

M.base_30 = {
  white         = "{{colors.on_surface.default.hex}}",
  darker_black  = "{{colors.surface.default.hex | lighten: -3}}",
  black         = "{{colors.surface.default.hex}}", -- nvim 背景，与 kitty 背景完全一致
  black2        = "{{colors.surface.default.hex | lighten: 3}}",
  one_bg        = "{{colors.surface.default.hex | lighten: 5}}",
  one_bg2       = "{{colors.surface.default.hex | lighten: 8}}",
  one_bg3       = "{{colors.surface.default.hex | lighten: 11}}",
  grey          = "{{colors.surface.default.hex | lighten: 15}}",
  grey_fg       = "{{colors.outline.default.hex}}", -- 注释色：预设里的 outline（Catppuccin overlay0 / Tokyo Night comment）
  grey_fg2      = "{{colors.outline.default.hex | lighten: 5}}",
  light_grey    = "{{colors.surface.default.hex | lighten: 28}}",
  red           = "{{colors.red.default.hex}}",
  baby_pink     = "{{colors.red.default.hex | lighten: 6}}",
  pink          = "{{colors.magenta.default.hex}}",
  line          = "{{colors.surface.default.hex | lighten: 7}}",
  green         = "{{colors.green.default.hex}}",
  vibrant_green = "{{colors.green.default.hex | lighten: 5}}",
  nord_blue     = "{{colors.blue.default.hex | lighten: -5}}",
  blue          = "{{colors.blue.default.hex}}",
  yellow        = "{{colors.yellow.default.hex}}",
  sun           = "{{colors.yellow.default.hex | lighten: 5}}",
  purple        = "{{colors.purple.default.hex}}",
  dark_purple   = "{{colors.purple.default.hex | lighten: -5}}",
  teal          = "{{colors.teal.default.hex}}",
  orange        = "{{colors.orange.default.hex}}",
  cyan          = "{{colors.sky.default.hex}}",
  statusline_bg = "{{colors.surface.default.hex | lighten: 2}}",
  lightbg       = "{{colors.surface.default.hex | lighten: 7}}",
  pmenu_bg      = "{{colors.primary.default.hex}}",
  folder_bg     = "{{colors.blue.default.hex}}",
  lavender      = "{{colors.lavender.default.hex}}",
}

M.base_16 = {
  base00 = "{{colors.surface.default.hex}}",
  base01 = "{{colors.surface.default.hex | lighten: 3}}",
  base02 = "{{colors.surface.default.hex | lighten: 6}}",
  base03 = "{{colors.surface.default.hex | lighten: 10}}",
  base04 = "{{colors.surface.default.hex | lighten: 14}}",
  base05 = "{{colors.on_surface.default.hex}}",
  base06 = "{{colors.on_surface.default.hex | lighten: 3}}",
  base07 = "{{colors.on_surface.default.hex | lighten: 6}}",
  base08 = "{{colors.red.default.hex}}",
  base09 = "{{colors.orange.default.hex}}",
  base0A = "{{colors.yellow.default.hex}}",
  base0B = "{{colors.green.default.hex}}",
  base0C = "{{colors.sky.default.hex}}",
  base0D = "{{colors.blue.default.hex}}",
  base0E = "{{colors.purple.default.hex}}",
  base0F = "{{colors.magenta.default.hex}}",
}

M.polish_hl = {
  treesitter = {
    ["@variable"]         = { fg = M.base_30.lavender },
    ["@property"]         = { fg = M.base_30.teal },
    ["@variable.builtin"] = { fg = M.base_30.red },
  },
}

M.type = "dark"

M = require("base46").override_theme(M, "matugen")

return M
