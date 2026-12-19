{
  system,
  lib,
  pkgs,
  ...
}:
with lib; let
  inherit (pkgs) callPackage;
in
  {
    omm = callPackage ./omm.nix {};
  }
