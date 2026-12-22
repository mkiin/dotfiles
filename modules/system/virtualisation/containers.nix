{ lib, ... }:
{
  _module.args.mkServiceContainer =
    {
      name,
      stateVersion,
      persist,
      requiredFiles ? _: [ ],
      module,
    }:
    let
      root = "/var/lib/services/${name}";
    in
    {
      persist.directories = [ root ];

      nixos =
        { config, ... }:
        {
          containers.${name} = {
            autoStart = true;
            ephemeral = true;
            privateNetwork = false;

            bindMounts = lib.genAttrs persist (path: {
              hostPath = root + path;
              isReadOnly = false;
            });

            config = {
              imports = [ module ];
              system.stateVersion = stateVersion;
            };
          };

          systemd.tmpfiles.rules = map (path: "d ${root}${path} - - - -") persist;
          systemd.services."container@${name}".unitConfig.AssertPathExists = map (path: root + path) (
            requiredFiles config.containers.${name}.config
          );
        };
    };
}
