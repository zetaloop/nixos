pkgs:
let
  source = builtins.fromJSON (builtins.readFile ./cat-cursor.json);
in
pkgs.stdenv.mkDerivation {
  pname = "cat-cursor";
  inherit (source) version;
  src = pkgs.requireFile {
    name = "cat-cursor.deb";
    inherit (source) hash;
    message = "Run ./update-cat-cursor with the Cat Cursor ${source.version} amd64 .deb from https://www.catcursor.space/";
  };

  nativeBuildInputs = with pkgs; [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];
  buildInputs = with pkgs; [
    stdenv.cc.cc.lib
    dbus
    gtk3
    webkitgtk_4_1
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
  ];
  runtimeDependencies = [ pkgs.libayatana-appindicator ];

  installPhase = ''
    runHook preInstall
    mv usr "$out"
    runHook postInstall
  '';

  # Cat Cursor uses APPIMAGE as the executable in its autostart entry.
  preFixup = ''
    gappsWrapperArgs+=(
      --set APPIMAGE /run/current-system/sw/bin/cat-cursor
      --prefix GST_PLUGIN_PATH_1_0 : "$out/lib/Cat Cursor/gstreamer-1.0"
    )
  '';
}
