# Rohaan's NixOS Config - Developer Packages

{ config, pkgs, ... }:

# List of Python Packages + Python 3
let
  myPython = pkgs.python3.withPackages (ps: with ps; [
    pip                       # Python Package Manager
    virtualenv                # Virtual Environments
    numpy                     # Numerical arrays
    scipy                     # gaussian_filter, map_coordinates
    pillow                    # Image loading
    scikit-image              # skimage.measure.profile_line
    astropy                   # FITS and calibrated data
    (sunpy.overridePythonAttrs (old: {
      doCheck = false;
      pythonImportsCheck = [ ];
    }))                       # Solar data helpers (one upstream test fails; import check needs a writable HOME)
    matplotlib                # Plotting, matplotlib.image
    (manim.overridePythonAttrs (old: { doCheck = false; }))  # Mathematical Animation Engine (tests broken upstream)
  ]);
in

{

  environment.systemPackages = with pkgs; [
    # Compilers
    gcc                       # C/C++ Compiler
    llvmPackages.clang        # C/C++ Compiler (Clang/LLVM)
    myPython                  # Python3 + Above packages
    texliveFull               # LaTeX
    openjdk17                 # Java (JDK)
    zig                       # Zig Compiler
    typst                     # Typst Compiler


    # Build Systems
    cmake                     # Cross-platform Build System
    meson                     # Build system
    ninja                     # Build system backend

    # Alternatives
    octave                    # GNU Octave (MATLAB-like)

    # Arduino
    arduino-ide               # Arduino IDE
    arduino-cli               # Arduino CLI

  ];

}
