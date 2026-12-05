{ inputs, ... }:
{
  den.aspects.development.agent.agy = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli
        ];
      };
  };
}
