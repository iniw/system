{
  lib,
  stdenv,
  stdenvNoCC,
  buildPackages,
  fetchurl,
  testers,

  # Linux build tools
  autoPatchelfHook,
  addDriverRunpath,
  runtimeShell,

  # Linux dynamic & runtime libraries
  adwaita-icon-theme,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  coreutils,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  gtk4,
  libdrm,
  libexif,
  libgbm,
  libglvnd,
  libkrb5,
  libpulseaudio,
  libuuid,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  qt6,
  kdePackages,
  snappy,
  speechd-minimal,
  systemdLibs,
  udev,
  vulkan-loader,
  wayland,
  widevine-cdm,
  xdg-utils,
  zlib,

  # Darwin build tools
  _7zz,
  makeBinaryWrapper,

  # Customization options
  commandLineArgs ? "",
  enableWidevine ? false,
  pulseSupport ? stdenv.hostPlatform.isLinux,
  libvaSupport ? stdenv.hostPlatform.isLinux,
  kerberosSupport ? stdenv.hostPlatform.isLinux,
  plasmaSupport ? false,
}:

let
  pname = "helium";
  version = "0.23.4.1";

  sources = {
    x86_64-linux = {
      url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-x86_64_linux.tar.xz";
      hash = "sha256-Bez6BMWjKXBGFWr8y3LDli0hCPpG2VZjmeA6dj0/0/o=";
    };
    aarch64-linux = {
      url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-arm64_linux.tar.xz";
      hash = "sha256-OnyFcFCY4c+exTlobpVKfqtKsaY5QC0fG9nlJBC7QQ8=";
    };
    x86_64-darwin = {
      url = "https://github.com/imputnet/helium-macos/releases/download/${version}/helium_${version}_x86_64-macos.dmg";
      hash = "sha256-+CTsztM1C2XffCoh4iWaY0GNz8xAl6ZwjOuZvghkjkE=";
    };
    aarch64-darwin = {
      url = "https://github.com/imputnet/helium-macos/releases/download/${version}/helium_${version}_arm64-macos.dmg";
      hash = "sha256-WM+nPeldCg7oQ2gHl7qpOBm9guM9/0CiZhYvVQ74Uzc=";
    };
  };

  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  linux =
    let
      deps = [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        expat
        fontconfig
        freetype
        gdk-pixbuf
        glib
        gtk3
        gtk4
        libdrm
        libexif
        libgbm
        libglvnd
        libuuid
        libx11
        libxcb
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxi
        libxkbcommon
        libxrandr
        libxrender
        libxscrnsaver
        libxshmfence
        libxtst
        nspr
        nss
        pango
        pciutils # ANGLE dlopens libpci to identify GPUs, including for VA-API device selection.
        pipewire
        qt6.qtbase
        snappy
        speechd-minimal
        systemdLibs
        udev
        vulkan-loader
        wayland
        zlib
      ]
      ++ lib.optional pulseSupport libpulseaudio
      ++ lib.optional libvaSupport libva
      ++ lib.optional kerberosSupport libkrb5
      ++ lib.optionals plasmaSupport [
        # KDE libraries need the libstdc++ they were built with, ahead of any older copy loaded by graphics drivers.
        stdenv.cc.cc.lib
        qt6.qtwayland
        kdePackages.plasma-integration
        kdePackages.breeze
      ];

      rpath = lib.makeLibraryPath deps + ":" + lib.makeSearchPathOutput "lib" "lib64" deps;
    in
    stdenv.mkDerivation (finalAttrs: {
      inherit pname version meta;

      __structuredAttrs = true;
      strictDeps = true;

      src = fetchurl { inherit (source) url hash; };

      dontConfigure = true;
      dontBuild = true;
      dontWrapQtApps = true;
      doInstallCheck = true;

      nativeBuildInputs = [
        autoPatchelfHook
        # Use makeShellWrapper from buildPackages so splicing works with strictDeps and
        # $NIXOS_OZONE_WL / $WAYLAND_DISPLAY expand at launch time.
        (buildPackages.wrapGAppsHook3.override { makeWrapper = buildPackages.makeShellWrapper; })
      ];

      buildInputs = deps ++ [
        adwaita-icon-theme
        gsettings-desktop-schemas
      ];

      installPhase = ''
        runHook preInstall

        mkdir -p "$out/bin" "$out/lib/helium" "$out/share/applications" "$out/share/icons/hicolor/256x256/apps"
        cp -a ./* "$out/lib/helium/"

        # Drop the unused Qt5 fallback shim; libqt6_shim.so is linked against qt6.qtbase.
        rm -f "$out/lib/helium/libqt5_shim.so"

        substituteInPlace "$out/lib/helium/helium-wrapper" \
          --replace-fail '#!/bin/sh' "#!${runtimeShell}" \
          --replace-fail 'CHROME_WRAPPER' 'WRAPPER' \
          --replace-fail 'CHROME_VERSION_EXTRA="custom"' 'CHROME_VERSION_EXTRA="nix"'

        ln -s "$out/lib/helium/helium-wrapper" "$out/bin/helium"

        # Replace bundled libvulkan.so.1 with the NixOS-patched loader so Vulkan ICDs under
        # /run/opengl-driver are discovered.
        rm -f "$out/lib/helium/libvulkan.so.1"
        ln -s "${lib.getLib vulkan-loader}/lib/libvulkan.so.1" "$out/lib/helium/libvulkan.so.1"

        ${lib.optionalString enableWidevine ''
          ln -s "${widevine-cdm}/share/google/chrome/WidevineCdm" "$out/lib/helium/WidevineCdm"
        ''}

        cp "$out/lib/helium/helium.desktop" "$out/share/applications/helium.desktop"
        substituteInPlace "$out/share/applications/helium.desktop" \
          --replace-fail 'Exec=helium' "Exec=$out/bin/helium"

        ln -s "$out/lib/helium/product_logo_256.png" "$out/share/icons/hicolor/256x256/apps/helium.png"

        runHook postInstall
      '';

      preFixup = ''
        gappsWrapperArgs+=(
          --prefix LD_LIBRARY_PATH : "${rpath}"
          --prefix XDG_DATA_DIRS : "${addDriverRunpath.driverLink}/share"
          --suffix PATH : "${
            lib.makeBinPath [
              xdg-utils
              coreutils
            ]
          }"
          --set CHROME_WRAPPER helium
          # Always put our own qtbase plugins first so a desktop session with a different Qt version
          # cannot make Qt load incompatible platform plugins and abort.
          --prefix QT_PLUGIN_PATH : "${qt6.qtbase}/${qt6.qtbase.qtPluginPrefix}"
          ${lib.optionalString plasmaSupport ''
            --prefix QT_PLUGIN_PATH : "${qt6.qtwayland}/${qt6.qtbase.qtPluginPrefix}"
            --prefix QT_PLUGIN_PATH : "${kdePackages.plasma-integration}/${qt6.qtbase.qtPluginPrefix}"
            --prefix QT_PLUGIN_PATH : "${kdePackages.breeze}/${qt6.qtbase.qtPluginPrefix}"
            --prefix NIXPKGS_QT6_QML_IMPORT_PATH : "${qt6.qtwayland}/${qt6.qtbase.qtQmlPrefix}"
          ''}
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
          --add-flags "--custom-update-server-url=about:blank"
          --add-flags "--simulate-outdated-no-au='Tue, 31 Dec 2099 23:59:59 GMT'"
          ${lib.optionalString (commandLineArgs != "") "--add-flags ${lib.escapeShellArg commandLineArgs}"}
        )
      '';

      installCheckPhase = ''
        runHook preInstallCheck
        "$out/bin/helium" --version
        runHook postInstallCheck
      '';

      passthru = mkPassthru finalAttrs;
    });

  darwin = stdenvNoCC.mkDerivation (finalAttrs: {
    inherit pname version meta;

    __structuredAttrs = true;
    strictDeps = true;

    src = fetchurl { inherit (source) url hash; };

    # Keep the upstream notarized app bundle untouched so its Apple code signature stays valid.
    dontPatch = true;
    dontConfigure = true;
    dontBuild = true;
    dontFixup = true;

    nativeBuildInputs = [
      _7zz
      makeBinaryWrapper
    ];

    sourceRoot = "Helium";

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/Applications" "$out/bin"
      cp -a "Helium.app" "$out/Applications/Helium.app"

      makeBinaryWrapper "$out/Applications/Helium.app/Contents/MacOS/Helium" "$out/bin/helium" \
        --add-flags "--custom-update-server-url=about:blank" \
        --add-flags "--simulate-outdated-no-au='Tue, 31 Dec 2099 23:59:59 GMT'" \
        ${lib.optionalString (commandLineArgs != "") "--add-flags ${lib.escapeShellArg commandLineArgs}"}

      runHook postInstall
    '';

    passthru = mkPassthru finalAttrs;
  });

  mkPassthru = finalAttrs: {
    updateScript = ./update.sh;
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Private, fast, and honest web browser based on Chromium";
    homepage = "https://helium.computer/";
    license =
      if enableWidevine && stdenv.hostPlatform.isLinux then
        lib.licenses.unfree
      else
        lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ wini ];
    platforms = builtins.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "helium";
    mainDarwinApp = "Helium.app";
  };
in
if stdenv.hostPlatform.isDarwin then
  darwin
else if stdenv.hostPlatform.isLinux then
  linux
else
  throw "Unsupported platform ${stdenv.hostPlatform.system}"
