{
  den.aspects.desktop.appearance = {
    noctalia-templates = {
      builtin = [
        "gtk3"
        "gtk4"
      ];
      community = [ "papirus-icons" ];
    };

    nixos =
      { pkgs, ... }:
      {
        fonts = {
          packages = with pkgs; [
            nerd-fonts.symbols-only
            nerd-fonts.jetbrains-mono

            noto-fonts-cjk-sans
            noto-fonts-cjk-serif
            noto-fonts
            noto-fonts-color-emoji

            udev-gothic-nf

            inter
            geist-font
          ];

          enableDefaultPackages = false;

          fontconfig = {
            aliases."JetBrainsMono Nerd Font".accept = [ "UDEV Gothic NF" ];

            defaultFonts = {
              serif = [ "Noto Serif CJK JP" ];
              sansSerif = [ "Noto Sans CJK JP" ];
              monospace = [ "UDEV Gothic NF" ];
              emoji = [ "Noto Color Emoji" ];
            };

            antialias = true;
            hinting.enable = false;
            subpixel.rgba = "rgb";
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.pointerCursor = {
          enable = true;
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Ice";
          size = 24;
          gtk.enable = true;
          x11.enable = true;
        };

        gtk = {
          enable = true;
          font = {
            name = "Inter";
            package = pkgs.inter;
            size = 11;
          };
          iconTheme = {
            name = "Papirus-Dark";
            package = pkgs.papirus-icon-theme;
          };
          colorScheme = "dark";
        };

        qt = {
          enable = true;
          platformTheme.name = "gtk3";
        };
      };
  };
}
