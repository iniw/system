{
  systemModule = {
    programs._1password-gui.customAllowedBrowsers = [ "helium" ];
  };

  homeManagerModule =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      xdg = {
        mimeApps.defaultApplications = lib.genAttrs [
          "application/xhtml+xml"
          "text/html"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
        ] (_: "helium.desktop");

        autostart.entries = [
          "${
            inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.helium
          }/share/applications/helium.desktop"
        ];
      };
    };
}
