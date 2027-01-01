{
  config,
  lib,
  inputs,
  pkgs,
  options,
  username,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # Include modules
    ../../modules/common.nix
    ../../modules/nvidia-prime-intel.nix
    ../../modules/cinnamon-desktop.nix
    ../../modules/desktop.nix
    ../../modules/printing.nix
    ../../modules/games.nix
    ../../modules/fonts.nix
    ../../modules/netbird.nix
    ../../modules/gitea.nix
    ../../modules/remote.nix
    ../../modules/virtualisation.nix
    ../../modules/docker.nix
    ../../modules/wine.nix
    ../../modules/ai_cuda.nix
    ../../modules/ai_agents.nix
    ../../modules/xrdp.nix
    ../../modules/nfs.nix
    ../../modules/xray.nix
  ];

  system.stateVersion = "26.05";

  nix.settings.experimental-features = ["nix-command" "flakes"];

  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
  ];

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
  boot.kernel.sysctl = {"vm.swappiness" = 10;};
  boot.kernelParams = ["ipv6.disable=1"];
  boot.kernelPackages = pkgs.linuxPackages;
  boot.tmp.useTmpfs = true;

  boot.plymouth.enable = false;

  swapDevices = [
    {
      device = "/swapfile";
      size = 32 * 1024;
    }
  ];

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

  hardware.graphics = {
    enable = true;
  };

  # hardware.pulseaudio = {
  #   enable = true;
  #   # Needed to prevent dummy audio devices from being picked up
  #   support32Bit = true;
  #   package = pkgs.pulseaudio.override {
  #     pulsAudioModules = [ pkgs.pulseaudio-module-xrdp ];
  # };

  services.pulseaudio = {
    enable = true;
    package = pkgs.pulseaudioFull;
    extraModules = [pkgs.pulseaudio-module-xrdp];
  };

  # Disable PipeWire to prevent conflicts
  services.pipewire.enable = false;

  networking.hostName = "msc-xalukyano"; # Define your hostname.
  networking.networkmanager.enable = true;
  #enp4s d8:43:ae:a5:05:77
  #networking.interfaces.enp4s0.useDHCP = true;
  #networking.interfaces.br0.useDHCP = true;
  #networking.interfaces.br0.macAddress = "d8:43:ae:a5:05:77";
  #networking.bridges = {
  #    "br0" = {
  #      interfaces = [ "enp4s0" ];
  #    };
  # };

  # sops = {
  #   age.keyFile = "/etc/age-key.txt";
  #   defaultSopsFile = ./secrets/secrets.yaml;
  #   defaultSopsFormat = "yaml";
  # };

  # Allow unfree packages
  nixpkgs.config.nvidia.acceptLicense = true;

  programs.nix-ld = {
    enable = true;
    libraries =
      options.programs.nix-ld.libraries.default
      ++ (
        with pkgs; [
          glib # libglib-2.0.so.0, libgthread-2.0.so.0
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
          libGL
        ]
      );
    # libraries = with pkgs; [
    #   zlib zstd stdenv.cc.cc curl openssl attr libssh bzip2 libxml2 acl libsodium util-linux xz systemd glib libGL
    # ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "-delete-older-than 7d";
  };

  #services.xserver.displayManager.defaultSession = "xfce";
  services.xserver.displayManager.startx.enable = true;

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
