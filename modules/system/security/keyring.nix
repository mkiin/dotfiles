{
  den.aspects.system.security.keyring = {
    nixos = {
      security.polkit.enable = true;

      services.gnome = {
        gnome-keyring.enable = true;
        gcr-ssh-agent.enable = false;
      };

      programs.seahorse.enable = true;

      security.pam.services.greetd.enableGnomeKeyring = true;
      security.pam.services.passwd.enableGnomeKeyring = true;
    };
  };
}
