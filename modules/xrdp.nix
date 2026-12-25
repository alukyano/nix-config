{pkgs, ...}: {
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
  '';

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
