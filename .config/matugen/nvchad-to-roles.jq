# NvChad 主题（base_30 / base_16）→ matugen 颜色角色。缺的颜色用相近的兜底。
.base_30 as $c | .base_16 as $b |
{
  surface:                   $c.black,
  surface_container_lowest:  $c.darker_black,
  surface_container_low:     $c.black2,
  surface_container:         $c.black,
  surface_container_high:    $c.one_bg,
  surface_container_highest: $c.one_bg2,
  on_surface:                $c.white,
  on_surface_variant:        ($c.light_grey // $b.base04),
  outline:                   $c.grey_fg,                   # NvChad 的注释色
  outline_variant:           $c.grey,
  shadow:                    $c.darker_black,
  primary:                   $b.base0E,                    # 关键字色，通常是主题的代表色
  on_primary:                $c.darker_black,
  primary_container:         $c.one_bg3,
  on_primary_container:      $c.white,
  secondary:                 $c.yellow,
  tertiary:                  $c.blue,
  error:                     $c.red,
  error_container:           $c.red,
  on_error_container:        $c.darker_black,
  red:                       $c.red,
  green:                     $c.green,
  yellow:                    $c.yellow,
  blue:                      $c.blue,
  magenta:                   ($c.pink // $b.base0E),
  cyan:                      ($c.cyan // $c.teal),
  purple:                    ($c.purple // $b.base0E),
  orange:                    ($c.orange // $b.base09),
  teal:                      ($c.teal // $c.cyan),
  sky:                       ($c.cyan // $c.teal),
  lavender:                  ($c.lavender // $c.white)
}
| {colors: with_entries(.value = {dark: {color: .value}, default: {color: .value}, light: {color: .value}})}
