{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.microsoft-edge ];

  xdg.mime.defaultApplications = {
    "text/html" = "microsoft-edge.desktop";
    "application/xhtml+xml" = "microsoft-edge.desktop";
    "x-scheme-handler/http" = "microsoft-edge.desktop";
    "x-scheme-handler/https" = "microsoft-edge.desktop";
  };
}
