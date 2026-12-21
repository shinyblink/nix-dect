{
  config,
  lib,
  pkgs,
  python3Packages,
  utils,
  ...
}: let
  cfg = config.services.ommstats;

  defaultUser = "ommstats";
  defaultGroup = "ommstats";
in {
  options.services.ommstats = with lib; {
    enable = mkEnableOption "ommstats";
    package = mkPackageOption pkgs "ommstats" {};

    configDir = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Path to ommstats config directory";
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = defaultUser;
      example = "yourUser";
      description = ''
        The user to run ommstats as.
        By default, a user named `${defaultUser}` will be created.
      '';
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = defaultGroup;
      example = "yourGroup";
      description = ''
        The group to run ommstats under.
        By default, a group named `${defaultGroup}` will be created.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.ommstats = {
      description = "OMM graphite exporter";
      after = [
        "network.target"
      ];
      wantedBy = ["multi-user.target"];

      #path = [
      #  myPython
      #  pkgs.wkhtmltopdf
      #];

      # TODO render a config from this, and make stuff actually configurable lol
      asdf = ''
        {
          "Hostname": "omm.example.com",
          "Port": 12622,
          "Username": "omm",
          "Password": "<private>",
          "GraphiteHost": "graphite.example.com",
          "GraphitePort": 2003,
          "Interval": 60,
          "Logging": {
            "IncludeScopes": false,
            "LogLevel": {
              "Default": "Information",
              "System": "Information",
              "Microsoft": "Information"
            },
            "Console": {
              "DisableColors": true
            }
          }
        }
      '';

      serviceConfig = {
        Type = "simple";
        User = "${cfg.user}";
        Group = "${cfg.group}";
        RuntimeDirectory = "ommstats";
        StateDirectory = "ommstats";
        WorkingDirectory = "/var/lib/ommstats";
        ExecStart = "${lib.getExe cfg.package} --cfg-dir ${cfg.configDir} export"; # todo
        #Restart = "on-failure";
      };
    };

    users.users.${defaultUser} = lib.mkIf (cfg.user == defaultUser) {
      isSystemUser = true;
      group = cfg.group;
      home = "/var/lib/ommstats";
      description = "ommstats daemon user";
    };

    users.groups.${defaultGroup} = lib.mkIf (cfg.group == defaultGroup) {};
  };
}
