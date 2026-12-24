{
  homeManagerModule = { inputs, pkgs, ... }: {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.helium ];
  };

  darwinSystemModule = {
    # Disable Sparkle's built-in auto-updater on macOS since Helium is managed by Nix.
    system.defaults.CustomUserPreferences."net.imput.helium" = {
      SUEnableAutomaticChecks = false;
      SUAutomaticallyUpdate = false;
    };
  };
}
