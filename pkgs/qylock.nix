{
  lib,
  stdenvNoCC,
  fetchgit,
  makeWrapper,
  quickshell,
  qt6,
  gst_all_1,
}:

stdenvNoCC.mkDerivation {
  pname = "qylock";
  version = "0-unstable-c2933f2";

  src = fetchgit {
    url = "https://github.com/Darkkal44/qylock.git";
    rev = "c2933f27b655a999911e6699e1b2c67e59cbd428";
    nonConeMode = true;
    sparseCheckout = [ "/LICENSE" "/quickshell-lockscreen/" "/themes/R1999_1/" ];
    hash = "sha256-++hy5y+m0xuV8DJUdEfe4cIXvJoyUKnLBJrW72E7Phc=";
  };

  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;

  # Authenticate the owner of this session with the dedicated PAM service.
  postPatch = ''
    substituteInPlace quickshell-lockscreen/shim/SddmShim.qml \
      --replace-fail 'pam.user = user;' 'pam.user = Quickshell.env("USER");' \
      --replace-fail 'id: pam' $'id: pam\n        config: "qylock"'
    substituteInPlace quickshell-lockscreen/lock_shell.qml \
      --replace-fail '            // Hyprland session lock fix
            if (Quickshell.env("XDG_CURRENT_DESKTOP") === "Hyprland" || Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") !== "") {
                Quickshell.execDetached(["hyprctl", "keyword", "misc:allow_session_lock_restore", "1"]);
            }
' ""
    substituteInPlace themes/R1999_1/Main.qml \
      --replace-fail '    Component.onCompleted: keyboard.numLock = true' ""
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/qylock" "$out/share/licenses/qylock"
    cp -r quickshell-lockscreen/{imports,shim,lock_shell.qml} "$out/share/qylock/"
    cp -r themes/R1999_1 "$out/share/qylock/"
    mkdir -p "$out/share/sddm/themes"
    cp -r themes/R1999_1 "$out/share/sddm/themes/"
    cp LICENSE "$out/share/licenses/qylock/"
    ln -sfn ${qt6.qt5compat}/lib/qt-6/qml/Qt5Compat/GraphicalEffects/private \
      "$out/share/qylock/imports/QtGraphicalEffects/private"

    makeWrapper ${lib.getExe quickshell} "$out/bin/qylock-lock" \
      --add-flags "--no-duplicate -p $out/share/qylock/lock_shell.qml" \
      --set QS_THEME R1999_1 \
      --set QS_THEME_PATH "$out/share/qylock/R1999_1" \
      --set XDG_SESSION_TYPE wayland \
      --set QML_XHR_ALLOW_FILE_READ 1 \
      --prefix QT_PLUGIN_PATH : ${qt6.qtmultimedia}/lib/qt-6/plugins \
      --prefix QML_IMPORT_PATH : "$out/share/qylock/imports:${qt6.qt5compat}/lib/qt-6/qml:${qt6.qtmultimedia}/lib/qt-6/qml" \
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${lib.makeSearchPath "lib/gstreamer-1.0" (with gst_all_1; [
        gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly
      ])}

    runHook postInstall
  '';

  meta = {
    description = "Qylock Quickshell session lock with the Reverse: 1999 - I theme";
    homepage = "https://github.com/Darkkal44/qylock";
    mainProgram = "qylock-lock";
    platforms = lib.platforms.linux;
  };
}
