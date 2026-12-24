{
  homeManagerModule = { pkgs, inputs, ... }: {
    home.packages =
      with pkgs;
      let
        inherit (inputs.self.packages.${stdenv.hostPlatform.system}) seeleseek space-rabbit;
      in
      [
        caffeine
        discord
        mos
        reflex-app
        seeleseek
        space-rabbit
        spotify
      ];
  };

  systemModule = {
    programs.mas = {
      enable = true;

      packages = {
        WhatsApp = 310633997;
        Xcode = 497799835;
      };

      update = false;
    };
  };
}
