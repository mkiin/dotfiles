{ inputs, ... }:
{
  den.aspects.development.agent.codex = {
    homeManager =
      { pkgs, ... }:
      let
        agentPackages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      in
      {
        home.packages = [ pkgs.bubblewrap ];

        programs.codex = {
          enable = true;
          package = agentPackages.codex;
          mutableSettings = true;
          settings = {
            sandbox_mode = "danger-full-access";
            approval_policy = "never";
            tui.auto_recap = false;
          };
        };
      };
  };
}
