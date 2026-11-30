{
  homeManagerModule =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      home.packages = [
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.rex
      ];

      # Rex puts `REX_BIN_DIR` at the front of `PATH` when it opens a terminal, before the shell's
      # startup files run. `hm-session-vars.nu` resets `PATH` to the nix-darwin default, so put
      # `REX_BIN_DIR` back at the front.
      programs.nushell.extraEnv = # nu
        ''
          if ($env.REX_BIN_DIR? | is-not-empty) {
            $env.PATH = ($env.PATH | where $it != $env.REX_BIN_DIR | prepend $env.REX_BIN_DIR)
          }
        '';
    };

  systemModule =
    {
      config,
      lib,
      user,
      ...
    }:
    let
      hmConfig = config.home-manager.users.${user};
    in
    {
      # nix-darwin sets `PATH` to a fixed list when a shell starts, which drops the `REX_BIN_DIR`
      # entry that Rex prepends.
      # https://www.superlogical.com/rex/docs/automate/cli#nix
      environment.interactiveShellInit = ''
        if [ -n "$REX_BIN_DIR" ]; then
          export PATH="$REX_BIN_DIR:$PATH"
        fi
      '';

      system.defaults.CustomUserPreferences."com.superlogical.rex" = {
        # Rex has no separate environment-variable setting for local terminals, so launch nushell
        # through `env` to set `NU_VENDOR_AUTOLOAD_DIR` before nushell reads it at startup.
        "Workspace.terminalStartupCommand" = lib.escapeShellArgs [
          "/usr/bin/env"
          "NU_VENDOR_AUTOLOAD_DIR=${hmConfig.home.profileDirectory}/share/nushell/vendor/autoload"
          (lib.getExe hmConfig.programs.nushell.package)
          "--config-home"
          hmConfig.programs.nushell.configDir
          "--experimental-options"
          "native-clip"
        ];
      };
    };
}
