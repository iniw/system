{
  homeManagerModule =
    { pkgs, ... }:
    let
      context = ./AGENTS.md;
      skills = ./skills;
    in
    {
      programs = {
        antigravity-cli = {
          enable = true;

          context.AGENTS = context;

          inherit skills;

          settings = {
            agentMode = "accept-edits";
            enableTerminalSandbox = false;
            toolPermission = "always-proceed";
            queuedMessages = "send-immediately";
          };

          mutableSettings = true;
        };

        codex = {
          enable = true;

          inherit context skills;

          settings = {
            sandbox_mode = "danger-full-access";
            approval_policy = "never";
          };

          mutableSettings = true;
        };

        claude-code = {
          enable = true;

          inherit context skills;

          settings = {
            attribution = {
              commit = "";
              pr = "";
            };

            autoMemoryEnabled = false;
          };

          mutableSettings = true;
        };

        git.ignores = [
          ".agents"
          ".claude"
          ".codex"
        ];
      };

      home.packages = with pkgs; [
        jq
        python3
        file
        binutils
      ];
    };
}
