
{ config, lib, pkgs, pkgs-unstable, username, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      # Include modules    
      ../../modules/common.nix
      #../../modules/syncthing.nix
      ../../modules/intel.nix
      ../../modules/cinnamon-desktop.nix
      #../../modules/xfce-desktop.nix
      ../../modules/desktop.nix
      ../../modules/games.nix
      ../../modules/fonts.nix
      ../../modules/netbird.nix
      ../../modules/rustdesk-stable.nix
      ../../modules/remote.nix
      ../../modules/virtualisation.nix
      ../../modules/docker.nix
      ../../modules/gitea.nix
      #../../modules/n8n.nix
      #../../modules/adb.nix
      ../../modules/wine.nix
      ../../modules/ai_cpu.nix
      ../../modules/xrdp-moon.nix
      ../../modules/ai_agents.nix 
      #../../modules/civ.nix
      ../../modules/xray.nix 
      ../../modules/zapret-moon.nix     
    ];

  system.stateVersion = "26.05";
  
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  
  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
  ];

  nix.settings = {
    substituters = [
      "https://tsinghua.edu.cn"
      "https://cache.nixos.org/"
    ];
    connect-timeout = 10;
    stalled-download-timeout = 15;
    download-attempts = 3;
    http2 = false;
  };
 
  # Bootloader.  
  boot.loader.systemd-boot.enable = true;
  boot.loader.grub.useOSProber = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Swappiness to reduce swapfile usage.
  boot.kernel.sysctl = { "vm.swappiness" = 10;};
  #boot.kernelParams = [ "ipv6.disable=1" ];
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.tmp.useTmpfs = true;

  swapDevices = [{
    device = "/swapfile";
    size = 16 * 1024;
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
  # systemd.sleep.extraConfig = ''
  #   AllowSuspend=no
  #   AllowHibernation=no
  #   AllowHybridSleep=no
  #   AllowSuspendThenHibernate=no
  #   '';


  services.pulseaudio = {
    enable = true;
    package = pkgs.pulseaudioFull;
    extraModules = [ pkgs.pulseaudio-module-xrdp ];
  };

  networking.hostName = "moon"; # Define your hostname.
  networking.networkmanager.enable = true;
  # enp44s0 58:47:ca:7c:db:e9
  networking.interfaces.enp44s0.useDHCP = true;
  networking.interfaces.br0.useDHCP = true;
  networking.interfaces.br0.macAddress = "58:47:ca:7c:db:e9";
  networking.bridges = {
    "br0" = {
      interfaces = [ "enp44s0" ];
    };
  }; 
  # Allow unfree packages
  #nixpkgs.config.nvidia.acceptLicense = true;
  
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
}

