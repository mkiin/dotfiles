{ inputs, ... }:
{
  den.aspects.development.agent.skills = {
    homeManager = {
      imports = [ inputs.agent-skills.homeManagerModules.default ];

      programs.agent-skills = {
        enable = true;
        sources.ponytail = {
          path = inputs.ponytail-skill;
          subdir = "skills";
        };
        skills.enableAll = [ "ponytail" ];
        targets.agents = {
          enable = true;
          dest = "$HOME/.agents/skills";
          structure = "copy-tree";
        };
      };
    };
  };
}
