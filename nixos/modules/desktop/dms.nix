# Rohaan's NixOS Config - Dux Shell (formerly Dank Material Shell) settings

{ config, pkgs, lib, ...}:

let
  unstableSrc = builtins.fetchTarball {
    url    = "https://github.com/NixOS/nixpkgs/archive/c555305170f8bdcc9d420912c04cdf3d6d61d08c.tar.gz";
    sha256 = "0ansxaygwmb5mbqp52ljnzpb82sg54jl8z5vvjfa9ba62l50yqrz";
  };
  unstable = import unstableSrc { config = config.nixpkgs.config; };
in

{
  # Use the unstable Dux modules in place of the 26.05 DMS ones
  disabledModules = [
    "programs/wayland/dms-shell.nix"
    "services/display-managers/dms-greeter.nix"
    "programs/dsearch.nix"
  ];

  imports = [
    "${unstableSrc}/nixos/modules/programs/wayland/dux-shell.nix"
    "${unstableSrc}/nixos/modules/services/display-managers/dux-greeter.nix"
    "${unstableSrc}/nixos/modules/programs/dux-search.nix"
  ];

  # The unstable modules default to pkgs.dux-*, which 26.05 lacks, so supply them
  nixpkgs.overlays = [
    (final: prev: {
      dux-shell   = unstable.dux-shell;
      dux-greeter = unstable.dux-greeter;
      dux-search  = unstable.dux-search;
      dux-gop     = unstable.dux-gop;
    })
  ];

  # Enable Dux Shell
  programs.dux-shell = {
    enable = true;

    systemd = {
      enable = true;
      restartIfChanged = true;
    };
  };

  # Enable Dux Search
  programs.dux-search.enable = true;

  # Enable Dux Greeter
  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = config.myConfig.desktop;
    configHome = config.myConfig.homeDir;
    configFiles = [
      "${config.myConfig.homeDir}/.config/DankMaterialShell/settings.json"
      "${config.myConfig.homeDir}/.local/state/DankMaterialShell/session.json"
    ];
  };


  # DMS preferred battery device
  environment.sessionVariables = {
    DMS_PREFERRED_BATTERY = "/org/freedesktop/UPower/devices/battery_BAT1";
  };

}
