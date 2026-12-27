{ pkgs, ... }:
{
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [
        pkgs.libpng
        pkgs.libxkbfile
        pkgs.libxcb
        pkgs.xcbutil
        pkgs.xcbutilkeysyms
        pkgs.xcbutilwm
        pkgs.xcbutilimage
        pkgs.xcbutilrenderutil
      ];
    };
  };
}
