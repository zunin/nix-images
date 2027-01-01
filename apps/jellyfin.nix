{ pkgs, ... }:
{
  sourceUrl = "https://github.com/jellyfin/jellyfin";
  pkg = pkgs.jellyfin; # 12.2
  port = 8096;
  volumes = [ "/config" "/media" "/cache" ];
  cmdArgs = [ "--datadir" "/config" "--configdir" "/config/config" "--cachedir" "/cache" "--logdir" "/config/log" ];
  # Include Intel VAAPI (iHD) and oneVPL (QSV) GPU runtimes for hardware
  # transcoding on Broadwell+ Intel iGPUs (e.g. Coffee Lake UHD 630).
  extraContents = [
    pkgs.intel-media-driver
    pkgs.vpl-gpu-rt
  ];
  # FFmpeg/libass need fontconfig for subtitles. The package supplies a config
  # and DejaVu fonts, but unlike the official image there is no /etc/fonts.
  # libva reads LIBVA_DRIVERS_PATH/LIBVA_DRIVER_NAME; libvpl reads ONEVPL_PRIORITY_PATH.
  extraEnv = [
    "FONTCONFIG_FILE=${pkgs.fontconfig}/etc/fonts/fonts.conf"
    "XDG_CACHE_HOME=/cache"
    "LIBVA_DRIVERS_PATH=${pkgs.intel-media-driver}/lib/dri"
    "LIBVA_DRIVER_NAME=iHD"
    "ONEVPL_PRIORITY_PATH=${pkgs.vpl-gpu-rt}/lib"
  ];
}
