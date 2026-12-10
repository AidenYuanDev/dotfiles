#!/bin/bash
# waybar 显卡模块：占用率；悬停显示温度和显存；85°C 以上标红
nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits |
awk -F', *' '{
  t = int($2 + 0.5)
  printf "{\"text\":\"󰢮 %d%%\",\"tooltip\":\"显卡 %d%% · %d°C\\n显存 %.1fG / %.1fG\",\"class\":\"%s\"}\n",
         $1, $1, t, $3/1024, $4/1024, (t >= 85 ? "hot" : "")
}'
