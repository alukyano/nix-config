{pkgs, ...}: {
  # CUPS network printing for the printers on the 192.168.55.0/24 LAN.
  #
  # services.printing.enable is also set by the desktop modules
  # (cinnamon-desktop.nix etc.); it is repeated here so this module is
  # self-contained and can be imported on its own.
  services.printing = {
    enable = true;

    # cups-filters ships a "PDF printer" PPD that passes PDF through
    # unchanged, but it lives in share/ppd/ (not linked into CUPS' model
    # dir), so cups-driverd cannot resolve it by name. The model dir in the
    # cups-progs aggregate is an empty symlink, so replace it with a real
    # directory holding that PPD. This lets PDF-native printers (the Brother
    # below) receive PDF directly instead of PWG-Raster, whose output the
    # Brother rejects with job-state-reasons=document-format-error.
    bindirCmds = ''
      rm -rf $out/share/cups/model
      mkdir -p $out/share/cups/model
      cp ${pkgs.cups-filters}/share/ppd/cupsfilters/Generic-PDF_Printer-PDF.ppd \
        $out/share/cups/model/Generic-PDF_Printer-PDF.ppd
    '';
  };

  environment.systemPackages = with pkgs; [
    system-config-printer # GUI for managing printers and printing test pages
  ];

  hardware.printers = {
    # The Brother is the fully verified printer; change or remove this if
    # you would rather have the Kyocera as the system default.
    ensureDefaultPrinter = "brother-dcp-l5500dn";

    # NOTE: list elements are space-separated (no commas) to match the
    # style used throughout this repo's imports.
    ensurePrinters = [
      {
        name = "brother-dcp-l5500dn";
        description = "Brother DCP-L5500DN mono laser (IPP, duplex)";
        # Host-based printer: it speaks PDF / PWG-raster / UFR over IPP and
        # has no PCL or PostScript emulation. Its PWG-Raster parser rejects
        # cups-filters' raster output (document-format-error), but it prints
        # native PDF perfectly, so use the PDF pass-through PPD installed by
        # services.printing.bindirCmds above. IPP gives two-way job status.
        deviceUri = "ipp://192.168.55.94:631/";
        model = "Generic-PDF_Printer-PDF.ppd";
        ppdOptions = {
          PageSize = "A4";
        };
      }
      {
        name = "kyocera-laser";
        description = "Kyocera mono laser MFP @ 192.168.55.80 (model unknown)";
        # No IPP, no SNMP, no mDNS, and the web UI's TLS is rejected by
        # OpenSSL 3, so the exact model cannot be detected remotely -> raw
        # socket (port 9100) plus the generic PCL driver. Kyocera mono
        # engines ship PCL6, so this is the safe default.
        # If the output comes out garbled or blank, switch `model` to
        # "drv:///sample.drv/generic.ppd" (PostScript) instead.
        deviceUri = "socket://192.168.55.80:9100";
        model = "drv:///sample.drv/generpcl.ppd";
        ppdOptions = {
          PageSize = "A4";
        };
      }
    ];
  };
}
