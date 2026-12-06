{ inputs, ... }:
{
  den.aspects.development.agent.opencode = {
    homeManager =
      { pkgs, ... }:
      let
        agentPackages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      in
      {
        programs.opencode = {
          enable = true;
          package = agentPackages.opencode;
          settings = {
            model = "opencode/deepseek-v4.1-flash-free";
            permission = "allow";
          };
          cli.theme = {
            name = "system";
            mode = "system";
          };
        };
      };
  };
}
