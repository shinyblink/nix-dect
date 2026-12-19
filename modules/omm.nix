{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.nix-event.omm;
in {
  options.nix-event.omm = with lib; {
    enable = mkEnableOption "Mitel Open Mobility Manager (OMM)";
    package = mkPackageOption pkgs "sip-dect" {};
  };

  config = lib.mkIf cfg.enable {
    systemd.services.omm = {
      wantedBy = ["multi-user.target"];
      description = "Mitel Open Mobility Manager (OMM)";
      environment = {
        LD_LIBRARY_PATH = "${cfg.package}/lib/:$LD_LIBRARY_PATH";
      };
      path = with pkgs; [gnutar gzip];
      serviceConfig = {
        WorkingDirectory = "${cfg.package}";

        # daemon operation
        # - telnet console on 8107, no log output whatsoever anywhere else
        ExecStart = "${cfg.package}/bin/SIP-DECT -daemon";
        Type = "forking";
        # TODO:

        # TTY operation
        # - logs only on tty2, no storage, no journald
        # - console on tty2
        #ExecStart = "${cfg.package}/bin/SIP-DECT";
        #Type = "simple";
        #StandardInput = "tty"; # Needed, else it will spay the logs with the interactive shell
        #TTYPath = "/dev/tty2";
        #TTYReset = "yes";
        #TTYVHangup = "yes";

        # TODO: find a way for logging to journald but also keeping the telnet console
        # This *should* run without a real TTY? we lose the console though if i/o runs through systemd
        # additionally though, there is a mechanism for file output but the conditions for that to activate are not 100% clear
        # (more reversing is needed)

        # By default OMM will refuse to start without root
        # hidden option -noroot bypasses this
        # TODO: test this option
        # known drawback:
        # OMM will not attempt to set any thread priorities and/or touch scheduler settings if it's not running as root

        # These findings are with 8.3SP4, maybe later OMM versions are better linux citizens...
      };
    };
  };
}
