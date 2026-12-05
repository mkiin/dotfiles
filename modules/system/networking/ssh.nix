{
  den.aspects.system.networking.ssh = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.openssh ];
        programs.ssh.startAgent = true;
      };

    homeManager =
      { config, host, ... }:
      {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings."github.com" = {
            IdentityFile = "${config.home.homeDirectory}/.ssh/${host.name}";
            IdentitiesOnly = true;
          };
        };
      };
  };
}
