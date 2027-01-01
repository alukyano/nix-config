# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  pkgs,
  username,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # Include modules
    ../../modules/common.nix
    ../../modules/nvidia-prime-amd.nix
    ../../modules/cinnamon-desktop.nix
    ../../modules/desktop.nix
    #../../modules/games.nix
    ../../modules/fonts.nix
    ../../modules/netbird.nix
    #../../modules/rustdesk.nix
    ../../modules/remote.nix
    ../../modules/virtualisation.nix
    ../../modules/docker.nix
    ../../modules/ai_cuda.nix
    ../../modules/xrdp.nix
    ../../modules/ai_agents.nix
    ../../modules/nfs.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "26.11";

  nix.settings.experimental-features = ["nix-command" "flakes"];

  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
  ];

  nix.settings = {
    substituters = [
      "https://cache.nixos.org"
    ];
    connect-timeout = 10;
    stalled-download-timeout = 15;
    download-attempts = 3;
    max-substitution-jobs = 2;
    http2 = false;
  };

  # Swappiness to reduce swapfile usage.
  boot.kernel.sysctl = {"vm.swappiness" = 10;};
  boot.kernelParams = ["ipv6.disable=1"];
  boot.kernelPackages = pkgs.linuxPackages;
  boot.tmp.useTmpfs = true;

  swapDevices = [
    {
      device = "/swapfile";
      size = 16 * 1024;
    }
  ];

  # systemd.services.nix-daemon.environment = {
  #   http_proxy = "http://192.168.55.73:3333";
  #   https_proxy = "http://192.168.55.73:3333";
  #   all_proxy = "socks5://192.168.55.73:4444";
  # };

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  networking.hostName = "saturn"; # Define your hostname.
  #networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.";

  # Enable networking
  networking.networkmanager.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.nvidia.acceptLicense = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      zlib
      zstd
      stdenv.cc.cc
      curl
      openssl
      attr
      libssh
      bzip2
      libxml2
      acl
      libsodium
      util-linux
      xz
      systemd
      glib
      libGL
    ];
  };

  environment.systemPackages = with pkgs; [
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "-delete-older-than 7d";
  };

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
