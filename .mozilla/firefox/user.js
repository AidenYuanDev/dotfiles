// 视频硬解 (NVIDIA VA-API via libva-nvidia-driver)，2026-11-15 实测
// 单独这几项不会启用硬解：还需要环境变量 MOZ_DISABLE_RDD_SANDBOX=1
user_pref("media.ffmpeg.vaapi.enabled", true);
user_pref("media.hardware-video-decoding.force-enabled", true);
user_pref("widget.dmabuf.force-enabled", true);
