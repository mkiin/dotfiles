{
  den.aspects.system.accounts = {
    secrets = [
      {
        name = "user-password";
        recipients = [
          "desktops"
          "servers"
        ];
        neededForUsers = true;
        mode = "0400";
      }
    ];

    nixos =
      { pkgs, ... }:
      {
        users.mutableUsers = false;

        users.groups = {
          plugdev = { };
          uinput = { };
        };

        environment.shells = [ pkgs.bashInteractive ];
      };

    user =
      { osConfig, ... }:
      {
        hashedPasswordFile = osConfig.security.nix-secrets.secrets.user-password.path;
        extraGroups = [
          "users"
          "wheel"
          "networkmanager"
          "dialout"
        ];
      };
  };
}
