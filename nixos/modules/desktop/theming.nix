# Rohaan's NixOS Config - Dracula Theming

{ config, pkgs, ...}:

let
  # qt6ct palette (Dracula)
  qt6ctDracula = pkgs.writeText "dracula.conf" ''
    [ColorScheme]
    active_colors=#fff8f8f2, #ff44475a, #ff6272a4, #ff50546b, #ff21222c, #ff343746, #fff8f8f2, #ffffffff, #fff8f8f2, #ff282a36, #ff282a36, #ff191a21, #ffbd93f9, #ff282a36, #ff8be9fd, #ffff79c6, #ff2f3140, #ff000000, #ff44475a, #fff8f8f2, #80f8f8f2, #ffbd93f9
    inactive_colors=#fff8f8f2, #ff44475a, #ff6272a4, #ff50546b, #ff21222c, #ff343746, #fff8f8f2, #ffffffff, #fff8f8f2, #ff282a36, #ff282a36, #ff191a21, #ff6272a4, #ff282a36, #ff8be9fd, #ffff79c6, #ff2f3140, #ff000000, #ff44475a, #fff8f8f2, #80f8f8f2, #ff6272a4
    disabled_colors=#ff6272a4, #ff3a3d4e, #ff6272a4, #ff50546b, #ff21222c, #ff343746, #ff6272a4, #ffffffff, #ff6272a4, #ff282a36, #ff282a36, #ff191a21, #ff44475a, #ff6272a4, #ff8be9fd, #ffff79c6, #ff2f3140, #ff000000, #ff44475a, #fff8f8f2, #806272a4, #ff44475a
  '';

  # qt6ct settings
  qt6ctConf = pkgs.writeText "qt6ct.conf" ''
    [Appearance]
    color_scheme_path=${qt6ctDracula}
    custom_palette=true
    icon_theme=Papirus-Dark
    standard_dialogs=default
    style=Fusion
  '';
in

{
  environment.systemPackages = with pkgs; [

    # QT Framework
    libsForQt5.qt5ct          # QT5 Framework
    libsForQt5.qt5.qtwayland  # QT5 Wayland
    kdePackages.qt6ct         # QT6 Configuration
    kdePackages.qtwayland     # QT6 Wayland
    libsForQt5.qtstyleplugins

    # GTK Framework
    adw-gtk3

    # Colour Theming
    matugen
    dracula-theme
    papirus-icon-theme
  ];

  # GTK Theming
  programs.dconf = {
    enable = true;
    profiles.user.databases = [{
      settings."org/gnome/desktop/interface" = {
        gtk-theme = "Dracula";
        color-scheme = "prefer-dark";
      };
    }];
  };

  # QT Theming (gtk2 platform theme kept for apps that need it)
  qt = {
    enable = true;
    platformTheme = "gtk2";
    style = "gtk2";
  };

  # qt6ct config, linked into place at login (read-only; edit it above instead)
  systemd.user.tmpfiles.rules = [
    "d %h/.config/qt6ct 0755 - - -"
    "L+ %h/.config/qt6ct/qt6ct.conf - - - - ${qt6ctConf}"
  ];

  # GTK cursor settings for XWayland apps
  environment.etc."gtk-3.0/settings.ini".text = ''
      [Settings]
      gtk-cursor-theme-name=BreezeX-RosePine-Linux
      gtk-cursor-theme-size=24
  '';

  # Cursor theme
  environment.sessionVariables = {
    XCURSOR_THEME = "BreezeX-RosePine-Linux";
    XCURSOR_SIZE = "24";
  };

}
