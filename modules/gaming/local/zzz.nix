{
  den.aspects.gaming.local.zzz = {
    nixos = {
      services.input-remapper.enable = true;
    };

    homeManager = {
      # keyd already grabs the physical keyboard, so listen to its output.
      xdg.configFile."input-remapper-2/presets/keyd virtual keyboard/ZZZ.json".text = builtins.toJSON [
        {
          input_combination = [
            {
              type = 1; # EV_KEY
              code = 66; # KEY_F8
            }
          ];
          target_uinput = "keyboard";
          macro_key_sleep_ms = 50;
          output_symbol = "toggle(key(KEY_1).wait(400))";
        }
      ];
    };
  };
}
