{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  bash,
  quickshell,
  niri,
  swaylock,
  socat,
  bluez,
  brightnessctl,
  psmisc,
  glib,
  gsettings-desktop-schemas,
  configFile,
}:
stdenvNoCC.mkDerivation {
  pname = "mesa-shell";
  version = "unstable-2026-10-26";

  src = fetchFromGitHub {
    owner = "accmeboot";
    repo = "mesa-shell";
    rev = "09046397ac3898682e33718a1bc3c676cc02756c";
    hash = "sha256-h/UEIRmOu56Wm7NLbXnXdiLo8dUqZbPEyiS/PDl2iiE=";
  };

  nativeBuildInputs = [ makeWrapper ];
  patches = [ ./niri.patch ];

  installPhase = ''
    runHook preInstall

    shellDir="$out/share/mesa-shell"
    mkdir -p "$shellDir" "$out/bin"
    cp -r Components Modules Services assets shell.qml "$shellDir/"
    rm -r "$shellDir/assets/screenshots"
    rm "$shellDir/Services/SwayService.qml"
    cp ${./CompositorService.qml} "$shellDir/Services/CompositorService.qml"
    cp ${if configFile == null then "config.example.json" else configFile} "$shellDir/config.json"
    cp LICENSE "$shellDir/LICENSE"

    makeWrapper ${lib.getExe bash} "$out/bin/mshell" \
      --add-flags ${./mshell.sh} \
      --set MESA_SHELL_CONFIG "$shellDir" \
      --prefix PATH : ${lib.makeBinPath [
        quickshell
        niri
        swaylock
        socat
        bluez
        brightnessctl
        psmisc
        glib
      ]} \
      --prefix XDG_DATA_DIRS : "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}"

    runHook postInstall
  '';

  meta = {
    description = "Mesa-shell desktop shell adapted for Niri";
    homepage = "https://github.com/accmeboot/mesa-shell";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "mshell";
  };
}
