{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  platform = stdenvNoCC.hostPlatform.system;
  releaseAssets = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-musl";
      hash = "sha256-nz0iSo3OOPfhUcYUB6tu3bPHoYJ18T6zdDMCsaEgxmw=";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-musl";
      hash = "sha256-J/fsJAdm8BR/MJ3NRjk7uKIMdmEUBSOiAldNiTCeOY0=";
    };
  };
  asset = releaseAssets.${platform} or (throw "honk-core has no release for ${platform}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "honk-core";
  version = "0.1.0-beta.7";

  src = fetchurl {
    url = "https://github.com/daeuniverse/honk/releases/download/v${finalAttrs.version}/honk-core-v${finalAttrs.version}-${asset.target}-full.tar.gz";
    inherit (asset) hash;
  };

  dontBuild = true;
  dontFixup = true; # Preserve the upstream static binary.

  installPhase = ''
    runHook preInstall
    install -Dm755 honk-core "$out/bin/honk-core"
    install -Dm644 LICENSE "$out/share/doc/honk-core/LICENSE"
    cp -r doona doona-lite "$out/share/doc/honk-core/"
    runHook postInstall
  '';

  meta = {
    description = "eBPF transparent proxy engine from daeuniverse";
    homepage = "https://github.com/daeuniverse/honk";
    license = lib.licenses.gpl3Only;
    mainProgram = "honk-core";
    platforms = builtins.attrNames releaseAssets;
  };
})
