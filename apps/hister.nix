{ pkgs, ... }:
let
  # Hister uses yt-dlp to extract video metadata and convert subtitles to VTT.
  # Add ffmpeg explicitly below; omit yt-dlp's other media post-processors.
  # The locked yt-dlp also includes its EJS solver and Deno runtime.
  ytDlp = pkgs.yt-dlp.override {
    atomicparsleySupport = false;
    ffmpegSupport = false;
    rtmpSupport = false;
  };
in
{
  sourceUrl = "https://github.com/asciimoo/hister";
  pkg = pkgs.hister;
  port = 4433;
  volumes = [ "/hister/search-data" "/hister/data" ];
  # `hister` with no args is the client CLI; `listen` starts the server.
  cmdArgs = [ "listen" ];
  # config.yml lives in /hister/data and is read from cwd (./config.yml).
  workdir = "/hister/data";
  # Add the runtime closure to the image and expose its executable to Hister.
  extraContents = [ ytDlp pkgs.ffmpeg-headless ];
  extraPath = [ pkgs.hister ytDlp pkgs.ffmpeg-headless ]; # CLI, extractor, subtitle conversion
  # Subtitle extraction uses os.MkdirTemp; the distroless image needs /tmp.
  extraFakeRootCommands = ''
    mkdir -p ./tmp
    chmod 1777 ./tmp
  '';
  extraEnv = [ "HISTER__SERVER__ADDRESS=0.0.0.0:4433" "HISTER_DATA_DIR=/hister/search-data" ];
}
