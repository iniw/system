{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rex";
  version = "1.0.0-2275";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://blob.superlogical.com/public/rex-app/stable/Rex-${finalAttrs.version}.dmg";
    hash = "sha256-bDkZ7sG1zKglqY/LvMSTadlmOuCRzz7IHbShTUCkbb0=";
  };

  nativeBuildInputs = [ undmg ];

  sourceRoot = ".";

  # Keep the signed app bundle untouched; fixupPhase also fails on a dangling symlink in Sparkle.framework.
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications"
    cp -R "Rex.app" "$out/Applications"

    runHook postInstall
  '';

  meta = {
    description = "Native terminal emulator and multiplexer";
    homepage = "https://www.superlogical.com/rex";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ wini ];
    platforms = lib.platforms.darwin;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
