{
  pkgs,
  lib,
  ...
}: {
  services.xrdp.enable = true;
  services.xrdp.openFirewall = true;
  services.xrdp.audio.enable = true;
  services.xrdp.defaultWindowManager = "cinnamon-session";

  # xrdp sessions run their own X server (xorgxrdp), which does not inherit
  # services.xserver.xkb.* from the display manager and therefore defaults to
  # the "us" layout only -- Russian cannot be typed in a remote session. Apply
  # the same us,ru layout + Ctrl+Shift toggle used on the local session.
  services.xrdp.extraConfDirCommands = ''
    sed -i '/profile/a setxkbmap -layout us,ru -option grp:ctrl_shift_toggle' $out/startwm.sh

    # The 32 KiB default socket buffers are below the bandwidth-delay product of
    # a gigabit LAN, which can throttle bulk_compression throughput.
    sed -i 's/^#tcp_send_buffer_bytes=.*/tcp_send_buffer_bytes=262144/' $out/xrdp.ini
    sed -i 's/^#tcp_recv_buffer_bytes=.*/tcp_recv_buffer_bytes=262144/' $out/xrdp.ini

    # xrdp does not autodetect link speed: the client sends a single connectionType
    # byte and anything out of range is treated as LAN, so every session here is
    # encoded with the uncapped [x264.lan] profile. That profile bursts far past
    # what slower links can drain, queuing frames and stalling the desktop. Cap it
    # at a broadband-high ceiling so all links get a sane limit.
    sed -i '/^\[x264\.lan\]/a vbv_max_bitrate = 8_000\nvbv_buffer_size = 800' $out/gfx.toml

    # 32-bit colour triples the pixel data the encoder has to push for no visible
    # gain on a typical desktop; 24-bit relieves that bandwidth pressure.
    sed -i 's/^max_bpp=.*/max_bpp=24/' $out/xrdp.ini
  '';

  # Cinnamon's window animations and startup fade are rendered on the CPU inside
  # the xrdp session (xorgxrdp has no GPU), so every animated frame is re-encoded
  # and sent over the wire. Turning them off removes that load. This is a shared
  # system dconf database, so it applies to the local session too -- the two
  # sessions share one dconf-service, so per-session profiles are not possible.
  # Neither key is set explicitly in the user dconf database, so these values
  # apply without needing locks.
  #
  # The keyboard entry is here rather than only in startwm.sh because Cinnamon's
  # csd-keyboard plugin re-applies org.cinnamon.desktop.input-sources from dconf
  # on every session start and overrides the setxkbmap injected into startwm.sh.
  # Without grp:ctrl_shift_toggle in xkb-options the ru layout is loaded but no
  # key combination reaches it, so remote sessions stay English-only. sources is
  # built as a(ss) (array of tuples) on purpose: a plain Nix list serializes to
  # aas and gsettings then reads the value back as an empty array.
  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/cinnamon" = {
          "desktop-effects" = false;
          "startup-animation" = false;
        };
        "org/cinnamon/desktop/input-sources" = {
          sources = lib.gvariant.mkArray (map lib.gvariant.mkTuple [["xkb" "us"] ["xkb" "ru"]]);
          xkb-options = ["grp:ctrl_shift_toggle" "terminate:ctrl_alt_bksp"];
        };
      };
    }
  ];

  # nixpkgs builds xrdp without an H.264 encoder, so the GFX channel is limited
  # to RFX (sluggish for video / heavy UI changes). Enable x264 so xrdp can use
  # H.264 (gfx.toml default order is ["H.264", "RFX"]). The NixOS module runs
  # ${pkgs.xrdp} directly in its systemd units, so this has to be an overlay to
  # affect the daemon binary -- services.xrdp.package alone would not.
  nixpkgs.overlays = [
    (final: prev: {
      xrdp = prev.xrdp.overrideAttrs (old: {
        buildInputs = old.buildInputs ++ [final.x264];
        configureFlags = old.configureFlags ++ ["--enable-x264"];
      });
    })
  ];
}
