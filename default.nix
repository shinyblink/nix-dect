{
  system ? builtins.currentSystem,
  nixpkgs ? <nixpkgs>,
}: let
  pkgs = import nixpkgs {
    inherit system;
    overlays = [(import ./pkgs)];
  };
in
  {
    #lib = import ./lib {inherit pkgs;}; # functions
    modules = import ./modules; # NixOS modules
    inherit pkgs; # all packages
  }
  // {
    # shortcuts
    inherit (pkgs) mitel-api;
    inherit (pkgs) omm;
    inherit (pkgs) ommstats;
    inherit (pkgs) rfpproxy;
  }
