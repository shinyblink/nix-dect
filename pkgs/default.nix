final: prev:
let
  inherit (final) callPackage;
in {
  omm = callPackage ./sip-dect.nix {};
  mitel-api = callPackage ../pkgs/mitel-api.nix {};
  ommstats = callPackage ./ommstats.nix {};
  rfpproxy = callPackage ./rfpproxy.nix {};
}
