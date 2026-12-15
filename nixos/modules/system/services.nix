# Rohaan's Nix Config - System Services

{ config, pkgs, ... }:

{

  # mpris-scrobbler: build against curl with c-ares (the threaded resolver times out in its event loop)
  nixpkgs.overlays = [ (final: prev: {
    mpris-scrobbler = prev.mpris-scrobbler.override {
      curl = prev.curl.override { c-aresSupport = true; };
    };
  }) ];

  # Enable syncthing as a service
  services.syncthing = {
    enable           = true;
    user             = config.myConfig.username;
    dataDir          = config.myConfig.homeDir;
    configDir        = "${config.myConfig.homeDir}/.config/syncthing";
    openDefaultPorts = true;
  };


  # Scrobble MPRIS players as a user service
  systemd.user.services.mpris-scrobbler = {
    description = "mpris-scrobbler user daemon";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.mpris-scrobbler}/bin/mpris-scrobbler";
      Restart = "on-failure";
    };
  };

  # Discord Rich Presence for MPRIS players
  systemd.user.services.mprisence = {
    description = "mprisence Discord Rich Presence";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.mprisence}/bin/mprisence";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

}
