{pkgs, ...}: {
  ##################################################################################################################
  #
  # All alukyano Home Manager Configuration
  #
  ##################################################################################################################

  imports = [
    ../../home/core.nix
    ../../home/programs
    # ../../home/xfce
    # ../../home/fcitx5
    # ../../home/i3
    # ../../home/rofi
    # ../../home/shell
  ];


  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  programs.git.settings = {
    user.name = "alukyano";
    user.email = "alukyano@gmail.com";
  };

  dconf = {
    enable = true;
    settings."org/gnome/terminal/legacy/profiles:/:b1dcc9dd-5262-4d8d-a863-c897e6d979b9" = {
      font = "FiraCode Nerd Font 15";
      use-system-font = false;
      allow-bold = true;
      bold-color = "#ffffff";
    };
  };
}
