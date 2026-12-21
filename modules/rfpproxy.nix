{
  config,
  lib,
  pkgs,
  python3Packages,
  utils,
  ...
}: let
  cfg = config.nix-event.rfpproxy;

  defaultUser = "rfpproxy";
  defaultGroup = "rfpproxy";

  moduleNames = ["avm" "busyled" "compressipui" "mediatone" "morseled"];
in {
  options.nix-event.rfpproxy = let
    mkModuleOpts = module: {
      enable = lib.mkEnableOption "rfpproxy ${module}";
      extraArgs = lib.mkOption {
        type = lib.types.str;
        default = "";
      };
    };
  in {
    enable = lib.mkEnableOption "rfpproxy";
    package = lib.mkPackageOption pkgs "rfpproxy" {};

    user = lib.mkOption {
      type = lib.types.str;
      default = defaultUser;
      example = "yourUser";
      description = ''
        The user to run rfpproxy as.
        By default, a user named `${defaultUser}` will be created.
      '';
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = defaultGroup;
      example = "yourGroup";
      description = ''
        The group to run rfpproxy under.
        By default, a group named `${defaultGroup}` will be created.
      '';
    };

    ommConfPath = lib.mkOption {
      type = lib.types.str;
      default = "/opt/SIP-DECT/tmp/omm_conf_9.2.txt";
      description = ''
        Path to OMM's config file which rfpproxy needs for Things
      '';
    };

    modules = lib.mkOption {
      type = lib.types.submodule {
        options = builtins.listToAttrs (map (moduleName: {
            name = moduleName;
            value = mkModuleOpts moduleName;
          })
          moduleNames);
      };
      default = {};
      description = "Modules to run along with rfpproxy";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services =
      {
        rfpproxy = {
          description = "RFP Proxy";
          after = ["rfpproxy.service"];
          requires = ["rfpproxy.service"];
          wantedBy = ["multi-user.target"];

          environment = {
            ASPNETCORE_ENVIRONMENT = "Production";
            DOTNET_CLI_TELEMETRY_OPTOUT = "1";
          };
          serviceConfig = {
            Type = "simple";
            User = "${cfg.user}";
            Group = "${cfg.group}";
            RuntimeDirectory = "rfpproxy";
            StateDirectory = "rfpproxy";
            WorkingDirectory = "/var/lib/rfpproxy";
            AmbientCapabilities = "CAP_NET_ADMIN"; # for TPROXY
            # TODO put the client socket *somewhere runtime ish???*
            ExecStart = "${lib.getExe cfg.package} --config=${cfg.ommConfPath} -t -H 127.0.0.1 -s client.sock";
            Restart = "on-failure";
          };
        };
      }
      // builtins.listToAttrs (lib.mapAttrsToList (name: opts: {
          name = "rfpproxy-${name}";
          value = {
            description = "RFP Proxy - ${name}";
            after = [
              "rfpproxy.service"
            ];
            wantedBy = ["rfpproxy.service"];

            environment = {
              ASPNETCORE_ENVIRONMENT = "Production";
              DOTNET_CLI_TELEMETRY_OPTOUT = "1";
            };
            serviceConfig = {
              Type = "simple";
              User = "${cfg.user}";
              Group = "${cfg.group}";
              RuntimeDirectory = "rfpproxy";
              StateDirectory = "rfpproxy";
              WorkingDirectory = "/var/lib/rfpproxy";
              # TODO put the client socket *somewhere runtime ish???*
              ExecStart = "${cfg.package}/bin/${lib.strings.toLower name} -s client.sock ${opts.extraArgs}";
              Restart = "on-failure";
            };
          };
        })
        (lib.attrsets.filterAttrs (_n: opts: opts.enable) cfg.modules));

    users.users.${defaultUser} = lib.mkIf (cfg.user == defaultUser) {
      isSystemUser = true;
      group = cfg.group;
      home = "/var/lib/rfpproxy";
      description = "rfpproxy daemon user";
    };

    users.groups.${defaultGroup} = lib.mkIf (cfg.group == defaultGroup) {};

    networking.nftables = {
      tables = {
        nat = {
          family = "ip";
          content = ''
            chain prerouting {
              type nat hook prerouting priority dstnat; policy accept;
              iif eth0 tcp dport 16321 redirect to :16000
            }
          '';
        };
      };
      # nft check runs in a sandbox that, apparently, does not see eth0 :)
      checkRuleset = false;
    };

    # TODO: find a prettier representation of those commands...
    networking.localCommands = ''
      ip -4 rule add from 127.0.0.1/8 iif lo table 100
      ip route add local 0.0.0.0/0 dev lo table 100
    '';
  };
}
