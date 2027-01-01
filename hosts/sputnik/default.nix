
{ config, lib, pkgs, username, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      # Include modules    
      ../../modules/common.nix
      ../../modules/nvidia-sputnik.nix
      ../../modules/cinnamon-desktop.nix
      ../../modules/desktop.nix
      ../../modules/printing.nix
      ../../modules/games.nix
      ../../modules/fonts.nix
      ../../modules/netbird.nix
      ../../modules/rustdesk-unstable.nix
      ../../modules/remote.nix
      ../../modules/virtualisation.nix
      ../../modules/docker.nix
      ../../modules/ai_cuda.nix
      ../../modules/xrdp.nix
      ../../modules/ai_agents.nix
      ../../modules/gitea.nix    
      ../../modules/nfs.nix 
      ../../modules/xray.nix       
    ];

  system.stateVersion = "26.05";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  
  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
  ];

  # nix.settings.substituters = [
  #   "https://cache.nixos.org"
  # ];


  nix.settings = {
    substituters = [
      "https://cache.nixos.org/"
    ];
    connect-timeout = 10;
    stalled-download-timeout = 15;
    download-attempts = 3;
    max-substitution-jobs = 2;
    http2 = false;
  };
 
  # Bootloader.  
  boot.loader.systemd-boot.enable = true;
  boot.loader.grub.useOSProber = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Swappiness to reduce swapfile usage.
  boot.kernel.sysctl = { "vm.swappiness" = 10;};
  boot.kernelParams = [ "ipv6.disable=1" ];
  #boot.kernelPackages = pkgs.linuxPackages;
  boot.kernelPackages = pkgs.linuxPackages_6_12;
  boot.tmp.useTmpfs = true;

  

  swapDevices = [{
    device = "/swapfile";
    size = 32 * 1024;
  }];

  hardware.graphics = {
    enable = true;
  };

  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };

  services.pulseaudio = {
    enable = true;
    package = pkgs.pulseaudioFull;
    extraModules = [ pkgs.pulseaudio-module-xrdp ];
  };

  # systemd.sleep.extraConfig = ''
  #   AllowSuspend=no
  #   AllowHibernation=no
  #   AllowHybridSleep=no
  #   AllowSuspendThenHibernate=no
  #   '';

  networking.hostName = "sputnik"; # Define your hostname.
  networking.networkmanager.enable = true;

  # #enp3s0 38:05:25:30:7b:1b
  # networking.interfaces.enp3s0.useDHCP = true;
  # networking.interfaces.br0.useDHCP = true;
  # networking.interfaces.br0.macAddress = "38:05:25:30:7b:1b";
  # networking.bridges = {
  #   "br0" = {
  #     interfaces = [ "enp3s0" ];
  #   };
  # };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      zlib zstd stdenv.cc.cc curl openssl attr libssh bzip2 libxml2 acl libsodium util-linux xz systemd glib libGL
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options ="-delete-older-than 7d";
  };

  #services.xserver.displayManager.defaultSession = "xfce";
  services.displayManager.defaultSession = lib.mkForce "cinnamon";

  # Bind-монтируем локальную папку GGUF в ~/.shared, чтобы расшарить её по NFS
  # (fsType = "none" обязателен для bind-монтирований)
  fileSystems."/home/alukyano/.shared/GGUF" = {
    device = "/home/alukyano/GGUF";
    fsType = "none";
    options = ["bind"];
  };
  fileSystems."/home/alukyano/.shared/tela" = {
    device = "/home/alukyano/.tela";
    fsType = "none";
    options = ["bind"];
  };
  fileSystems."/home/alukyano/.shared/temp" = {
    device = "/home/alukyano/temp";
    fsType = "none";
    options = ["bind"];
  };    
}
