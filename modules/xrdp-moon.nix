# Moon-specific xrdp module: a copy of modules/xrdp.nix with the GLAMOR
# (xorgxrdp --enable-glamor) patch added below, so only moon renders its xrdp
# sessions through the GPU. Other hosts import the shared xrdp.nix, which has
# the H.264/x264 encoder but keeps the stock llvmpipe xorgxrdp.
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

    # startwm.sh and csd-keyboard set the us,ru keymap, but xrdp re-applies the
    # client's own layout on every connect and clobbers it. mstsc sends
    # keyboard_type 0x04 / subtype 0x00, which matches no section of
    # xrdp_keyboard.ini, so the [default] section is used and xorgxrdp installs
    # a bare single-group keymap with no options -- Cinnamon's tray layout
    # selector then only calls lock_layout_group, a no-op on one group, so Ru/En
    # never actually switch. The client keylayout mirrors the Windows input
    # language (0x409 US, 0x419 Russian), so map BOTH the us and ru keylayouts to
    # "us,ru" to always get a two-group keymap, and add a section matching the
    # standard 101/102-key client to supply the toggle options (the [default]
    # fallback only reads rdp_layouts/layouts_map, never options, so they must
    # live in a matched section).
    sed -i 's/^rdp_layout_us=us$/rdp_layout_us=us,ru/' $out/xrdp_keyboard.ini
    sed -i 's/^rdp_layout_ru=ru$/rdp_layout_ru=us,ru/' $out/xrdp_keyboard.ini

    # Some clients (e.g. Microsoft Remote Desktop for macOS) send keylayout
    # 0x00000000. No default_rdp_layouts entry equals 0, and the 16-bit
    # fallback in xrdp_load_keyboard_layout only runs when keylayout has bits
    # above 0xffff (false for 0), so the lookup fails and xrdp keeps its
    # hardcoded single-group "us" layout -- the toggle option is applied but
    # there is no second group to switch to. Map keylayout 0 to us,ru as well;
    # the 0x0 entry only matches keylayout 0, so it cannot shadow the real
    # 0x409/0x419 clients.
    sed -i '/^rdp_layout_pt=0x00000816$/a rdp_layout_none=0x00000000' $out/xrdp_keyboard.ini
    sed -i '/^rdp_layout_pt=pt$/a rdp_layout_none=us,ru' $out/xrdp_keyboard.ini

    printf '%s\n' \
      '[rdp_keyboard_ru]' \
      'keyboard_type=4' \
      'keyboard_subtype=1' \
      'options=grp:ctrl_shift_toggle,terminate:ctrl_alt_bksp' \
      'rdp_layouts=default_rdp_layouts' \
      'layouts_map=default_layouts_map' \
      >> $out/xrdp_keyboard.ini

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

    # Keep the session at 32 bpp. xrdp only negotiates the GFX channel -- and
    # with it the H.264/RFX codecs -- at 32 bpp; with max_bpp=24 it refuses the
    # GFX protocol ("server configuration is limited to 24 bpp"), never creates
    # an encoder, and every session silently falls back to raw bitmap capture
    # (CC_SIMPLE), which crawls over the link. H.264 then compresses the 32 bpp
    # surface far below what dropping to 24 bpp ever saved.
    sed -i 's/^max_bpp=.*/max_bpp=32/' $out/xrdp.ini

    # The NixOS module throws the daemon's logs away (LogFile=/dev/null,
    # EnableSyslog=false). Send them to the journal instead so codec negotiation
    # (GFX/H.264/RFX choice, connection type) is visible when debugging.
    sed -i 's/^EnableSyslog=false/EnableSyslog=true/' $out/xrdp.ini
  '';

  # Cinnamon's window animations and startup fade re-render and re-encode every
  # animated frame, which is still costly inside the xrdp session even with GPU
  # rendering enabled (see the xorgxrdp overlay below). Turning them off removes
  # that load. This is a shared system dconf database, so it applies to the local
  # session too -- the two sessions share one dconf-service, so per-session
  # profiles are not possible.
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
  #
  # The two input-source keys are locked because the user dconf database
  # (~/.config/dconf/user) is the first source in the profile and therefore wins
  # over this database for any key it defines. Cinnamon writes
  # org.cinnamon.desktop.input-sources.sources back to the user database, and a
  # stale single-entry value there ([('xkb','us')]) shadows this profile's
  # us,ru -- leaving one XKB group, which disables the Ctrl+Shift toggle and
  # hides the keyboard applet (it hides itself when there is only one source).
  # A lock in this file-db makes dconf bypass the user database for these keys,
  # so the profile value always wins.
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
      locks = [
        "/org/cinnamon/desktop/input-sources/sources"
        "/org/cinnamon/desktop/input-sources/xkb-options"
      ];
    }
  ];

  # nixpkgs builds xrdp without an H.264 encoder, so the GFX channel is limited
  # to RFX (sluggish for video / heavy UI changes). Enable x264 so xrdp can use
  # H.264 (gfx.toml default order is ["H.264", "RFX"]). The NixOS module runs
  # ${pkgs.xrdp} directly in its systemd units, so this has to be an overlay to
  # affect the daemon binary -- services.xrdp.package alone would not.
  #
  # nixpkgs also builds xorgxrdp without --enable-glamor (upstream default), so
  # the DRI3/glamor code paths -- including the DRMDevice/DRI3/DRMAllowList
  # options in the shipped xorg.conf -- are compiled out and every xrdp session
  # falls back to llvmpipe even when a real GPU is present. Enable glamor so
  # sessions render through the i915/amdgpu render node via DRI3. xorgxrdp is
  # defined inside the xrdp package and its store path is baked into sesman.ini
  # at build time, so xrdp is rebuilt too (the sed below repoints its [Xorg]
  # section at the patched xorgxrdp).
  nixpkgs.overlays = [
    (final: prev: {
      xrdp = prev.xrdp.overrideAttrs (old: {
        buildInputs = old.buildInputs ++ [final.x264];
        configureFlags = old.configureFlags ++ ["--enable-x264"];
        postInstall =
          old.postInstall
          + ''
            sed -i 's#${prev.xrdp.xorgxrdp}#${final.xorgxrdp}#g' $out/etc/xrdp/sesman.ini
          '';
      });

      xorgxrdp = prev.xrdp.xorgxrdp.overrideAttrs (old: {
        # --enable-glamor requires gbm, epoxy and egl (checked in configure.ac).
        buildInputs = old.buildInputs ++ [final.libgbm final.libepoxy final.mesa];
        configureFlags = (old.configureFlags or []) ++ ["--enable-glamor"];
      });
    })
  ];
}
