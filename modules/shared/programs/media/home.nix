{ pkgs, ... }:
{
  home.packages = with pkgs; [
    audacity
    ffmpeg
    yt-dlp
  ];
}
