{ lib, ... }:
{
  den.aspects.system.locale = {
    nixos =
      { host, ... }:
      {
        time.timeZone = "Asia/Tokyo";

        i18n.defaultLocale = "en_US.UTF-8";

        i18n.extraLocaleSettings = {
          LC_ADDRESS = "ja_JP.UTF-8";
          LC_IDENTIFICATION = "ja_JP.UTF-8";
          LC_MEASUREMENT = "ja_JP.UTF-8";
          LC_MONETARY = "ja_JP.UTF-8";
          LC_NAME = "ja_JP.UTF-8";
          LC_NUMERIC = "ja_JP.UTF-8";
          LC_PAPER = "ja_JP.UTF-8";
          LC_TELEPHONE = "ja_JP.UTF-8";
          LC_TIME = "en_US.UTF-8";
        };

        services.xserver.xkb.layout = host.keyboardLayout;
        console =
          if host.keyboardLayout == "us" then { keyMap = "us"; } else { useXkbConfig = lib.mkDefault true; };
      };
  };
}
