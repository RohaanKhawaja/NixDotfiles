# Rohaan's NixOS Config - MATLAB (FHS environment, imperative install in $HOME)

{ config, pkgs, ... }:

let
  release = "R2026b";

  matlabFHS = pkgs.buildFHSEnv {
    name = "matlab-fhs";

    # Based on MathWorks' own dependency list (container-images, matlab-deps/r2026b)
    targetPkgs = p: with p; [
      # Tools
      bash coreutils debianutils file gcc gfortran gnumake net-tools procps strace unzip wget which

      # Base libraries
      alsa-lib bzip2 cups dbus expat krb5 libcap libcap_ng libpulseaudio libsndfile libtirpc
      libuuid libxcrypt libxcrypt-legacy ncurses5 nspr nss numactl pam pcre2 stdenv.cc.cc.lib
      udev xz zlib

      # Graphics, fonts and GTK
      at-spi2-core cairo fontconfig freetype fribidi gdk-pixbuf glib gtk3 harfbuzz libdrm
      libgbm libGL libpng libxkbcommon pango pixman wayland
      gst_all_1.gstreamer gst_all_1.gst-plugins-base

      # X11
      libice libsm libx11 libxau libxcb libxcomposite libxcursor libxdamage libxdmcp libxext
      libxfixes libxfont_2 libxft libxi libxinerama libxrandr libxrender libxscrnsaver
      libxshmfence libxt libxtst libxxf86vm xkbcomp xkeyboard-config
      libxcb-cursor libxcb-image libxcb-keysyms libxcb-render-util libxcb-util libxcb-wm
    ];

    # MATLAB ships its own Qt, so keep the desktop's Qt settings and plugins away from it
    profile = ''
      unset QT_PLUGIN_PATH QT_QPA_PLATFORMTHEME QT_STYLE_OVERRIDE QML2_IMPORT_PATH
      export QT_QPA_PLATFORM=xcb
    '';

    runScript = "bash";
  };

  # Usage: matlab-install ~/Downloads/matlab_R2026b_Linux
  matlab-install = pkgs.writeShellScriptBin "matlab-install" ''
    cd "''${1:?usage: matlab-install /path/to/extracted/installer}" || exit 1
    ${matlabFHS}/bin/matlab-fhs ./install
    status=$?
    echo "installer exited with status $status"
    exit $status
  '';

  matlab = pkgs.writeShellScriptBin "matlab" ''
    exec ${matlabFHS}/bin/matlab-fhs "$HOME/.local/share/matlab/${release}/bin/matlab" "$@"
  '';

  # Dux-Shell Entry
  matlabDesktop = pkgs.makeDesktopItem {
    name = "matlab";
    desktopName = "MATLAB ${release}";
    exec = "matlab -desktop";
    icon = "${config.myConfig.homeDir}/.local/share/matlab/${release}/bin/glnxa64/cef_resources/matlab_icon.png";
    categories = [ "Development" "Science" "Math" ];
  };

in
{
    environment.systemPackages = [ matlabFHS matlab-install matlab matlabDesktop ];
}

# Uninstall:
#   1. Deactivate the licence (MathWorks account > Licence Center), if moving machines
#   2. rm -rf ~/.local/share/matlab/R2026b      # program
#   3. rm -rf ~/.matlab ~/.MathWorks            # prefs and licence data (affects all versions)
#   4. Delete this file and its import, then run nr
#   5. Optional: sudo nix-collect-garbage -d    # also removes all old generations (no rollback)
#
# To just free space: do step 2 only; reinstall later with matlab-install
