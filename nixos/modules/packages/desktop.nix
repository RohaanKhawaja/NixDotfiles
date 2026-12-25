# Rohaan's NixOS Config - Desktop packages

{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Browsers
    firefox                   # Primary Browser
    chromium                  # Chromium-Based Browser

    # Communication
    vesktop                   # Discord Client
    zapzap                    # Whatsapp Client

    # Media
    pear-desktop              # Youtube Music Client
    vlc                       # Media Player
    mpv                       # Media Player
    (symlinkJoin {
      name = "strawberry-qt6ct";
      paths = [ strawberry ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/strawberry \
          --set QT_QPA_PLATFORMTHEME qt6ct \
          --unset QT_STYLE_OVERRIDE
      '';
    })

    # Terminal Emulator
    kitty

    # Hardware
    polychromatic             # RGB Configuration
    baobab                    # GUI System Storage Viewer

    # Office & Productivity
    libreoffice-qt            # Office Suite
    hunspell                  # Spell Check
    hunspellDicts.en_GB-ise   # British English Spellcheck dictionary
    speedcrunch               # Calculator
    zed-editor                # Code Editor
    xournalpp                 # Handwriting App
    evince                    # PDF/Document Viewer

    # File Management/Downloads
    nautilus                  # Graphical File Manager
    localsend                 # Wireless File Transmission
    syncthing                 # Wireless File Sync
    qbittorrent               # Torrenting Client
    nicotine-plus             # P2P Music Client (Soulseek)
    switcheroo                # File convertor
    networkmanagerapplet      # Advanced Network Manager GUI
    universal-android-debloater # Android ADB Debloater

    # Creative Tools
    # bambu-studio            # 3D Printing Slicer (has build issues)
    kicad                     # Circuit & PCB Design Suite
    freecad                   # General CAD
    openscad                  # Parametric CAD Software
    # ltspice                   # Circuit Simulation (has build issues)
    drawio                    # Flowcharts and Diagrams
    inkscape                  # Vector Graphics Editor
    gimp                      # Image Manipulation
    audacity                  # Audio Recording
    obs-studio                # Screen Recording/Streaming
    snapshot                  # Camera App

  # KDE Packages
  ] ++ (with pkgs.kdePackages; [
    kate                      # Rich Text Editor
    kdeconnect-kde            # Phone-PC Sync
    ark                       # File Archiver
    gwenview                  # Image Viewer
    qrca                      # QR Code Scanning
  ]);

  # Enable for better file system navigation in GUI apps
  services.gvfs.enable = true;

}
