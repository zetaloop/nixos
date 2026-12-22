{ config, pkgs, ... }:
let
  session = "gnome-session@gnome-login.target";
in
{
  hardware.uinput.enable = true;
  users.users.gdm-greeter.extraGroups = [ "uinput" ];

  systemd.user.services.waynergy = {
    description = "Share Prime's keyboard and mouse at login";
    wantedBy = [ session ];
    partOf = [ session ];
    after = [ "org.gnome.Shell@gdm.service" ];
    unitConfig.ConditionUser = "gdm-greeter";

    # Resolve .local names directly while nscd restarts as Wi-Fi comes up.
    environment.LD_LIBRARY_PATH = config.system.nssModules.path;

    # GDM persists XDG_CONFIG_HOME per seat while the greeter's home lives in /run.
    preStart = ''
      mkdir -p "$XDG_CONFIG_HOME/waynergy/tls"
      cd "$XDG_CONFIG_HOME/waynergy"
      ln -sfn ${./waynergy.ini} config.ini

      if [[ ! -s tls/cert ]]; then
        ${pkgs.openssl}/bin/openssl req -x509 -newkey rsa:2048 -noenc -subj /CN=Delta-GDM -days 3650 -keyout tls/cert.tmp -out tls/cert.tmp -quiet
        mv tls/cert.tmp tls/cert
      fi
    '';

    serviceConfig = {
      UMask = "0077";
      ExecStart = "${pkgs.waynergy}/bin/waynergy --no-clip";
    };
  };
}
