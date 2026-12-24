{
  description = "Telephony stuff";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  outputs = {
    self,
    nixpkgs,
  }: let
    systems = [
      "aarch64-linux"
      "x86_64-linux"
      "i686-linux"
      "aarch64-freebsd"
      "x86_64-freebsd"
      "i686-freebsd"
      "aarch64-darwin"
      "x86_64-darwin"
    ];
    forAllSystems = nixpkgs.lib.genAttrs systems;

    nixpkgsFor = forAllSystems (system:
      import nixpkgs {
        inherit system;
        overlays = [self.overlays.default];
      });
  in {
    overlays.default = import ./pkgs;

    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);

    legacyPackages = forAllSystems (system: nixpkgsFor.${system});

    packages = forAllSystems (system: {
      default = nixpkgsFor.${system}.omm;
      inherit (nixpkgsFor.${system}) mitel-api;
      inherit (nixpkgsFor.${system}) omm;
      inherit (nixpkgsFor.${system}) ommstats;
      inherit (nixpkgsFor.${system}) rfpproxy;
    });

    nixosModules = import ./modules;

    checks = forAllSystems (system: {
      smoke = nixpkgsFor.${system}.callPackage ./tests/smoke.nix { inherit (self) nixosModules; };
    });
  };
}
