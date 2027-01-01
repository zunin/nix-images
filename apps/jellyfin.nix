{ pkgs, ... }:
{
  sourceUrl = "https://github.com/jellyfin/jellyfin";
  pkg = pkgs.jellyfin; # 12.2
  port = 8096;
  volumes = [ "/config" "/media" "/cache" ];
  cmdArgs = [ "--datadir" "/config" "--configdir" "/config/config" "--cachedir" "/cache" "--logdir" "/config/log" ];
  # Include Intel VAAPI (iHD) driver for hardware transcoding on Broadwell+
  # Intel iGPUs (Coffee Lake UHD 630).
  extraContents = [
    pkgs.intel-media-driver
  ];
  # FFmpeg/libass need fontconfig for text subtitles. fonts.conf lives in the
  # `out` output (the default derivation string resolves to `-bin`).
  # libva reads LIBVA_DRIVERS_PATH/LIBVA_DRIVER_NAME.
  extraEnv = [
    "FONTCONFIG_FILE=${pkgs.fontconfig.out}/etc/fonts/fonts.conf"
    "XDG_CACHE_HOME=/cache"
    "LIBVA_DRIVERS_PATH=${pkgs.intel-media-driver}/lib/dri"
    "LIBVA_DRIVER_NAME=iHD"
  ];
}
