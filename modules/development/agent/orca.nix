{ inputs, ... }:
{
  den.aspects.development.agent.orca = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.orca
        ];
      };
  };
}
