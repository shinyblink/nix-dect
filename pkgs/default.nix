final: prev: let
  inherit (final) callPackage;
in {
  dahdi-linux = final.linuxPackages.callPackage ./dahdi-linux.nix {};
  dahdi-tools = callPackage ./dahdi-tools.nix {};
  omm = callPackage ./sip-dect.nix {};
  mitel-api = callPackage ../pkgs/mitel-api.nix {};
  ommstats = callPackage ./ommstats.nix {};
  rfpproxy = callPackage ./rfpproxy.nix {};
}
