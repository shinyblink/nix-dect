final: prev:
let
  inherit (final) callPackage;
in {
  omm = callPackage ./sip-dect.nix {};
}
