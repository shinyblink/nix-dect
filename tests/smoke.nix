{ lib, testers, nixosModules }:

testers.nixosTest {
  name = "oom-smoke";
  nodes = {
    omm =
      { lib
      , config
      , pkgs
      , ...
      }:
      {
        imports = builtins.attrValues nixosModules;
        nix-event.omm = {
          enable = true;
        };
      };
  };

  testScript = ''
    start_all()
    omm.wait_for_unit('omm.service')
    omm.succeed('curl --fail -k https://localhost:443/home.html')
  '';
}