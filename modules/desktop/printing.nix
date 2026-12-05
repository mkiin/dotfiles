{
  den.aspects.desktop.printing = {
    persist.directories = [ "/var/lib/cups" ];

    nixos = {
      services.printing.enable = true;
    };
  };
}
