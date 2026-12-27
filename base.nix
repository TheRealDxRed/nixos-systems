{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot = {
    editor = false;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;
  boot.consoleLogLevel = 0;
  boot.kernelParams = [
    "quiet"
    "udev.log_level=3"
  ];
  boot.kernelPackages = pkgs.linuxPackages_latest;

  stylix = {
    enable = true;
    autoEnable = true;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
    options = "caps:swapescape";
  };
  console.useXkbConfig = true;

  # common system packages
  environment.systemPackages = with pkgs; [
    helix
  ];

  # my favourite shell is fish
  programs.fish.enable = true;

  # DO NOT CHANGE! EVER! EVEN IF YOU REALLY REALLY WANT TO!!!
  system.stateVersion = "26.11";
}
