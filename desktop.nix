{ pkgs, zetaloop, ... }:
{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.displayManager.gdm.autoSuspend = false;
  services.desktopManager.gnome.extraGSettingsOverridePackages = [ pkgs.gnome-settings-daemon ];
  services.desktopManager.gnome.extraGSettingsOverrides = ''
    [org.gnome.settings-daemon.plugins.power]
    sleep-inactive-ac-type='nothing'
  '';

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  i18n.inputMethod.ibus.engines = [ pkgs.ibus-engines.libpinyin ];

  fonts.packages = [ zetaloop.packages.${pkgs.stdenv.hostPlatform.system}.font-all ];

  programs.localsend.enable = true;

  environment.systemPackages = with pkgs; [
    deskflow
    gnomeExtensions.appindicator
    libreoffice
    rustdesk-flutter
    siyuan
    vscode
    wl-clipboard
    xpipe
  ];
}
