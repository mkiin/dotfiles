{
  den.aspects.system.core = {
    nixos =
      { pkgs, ... }:
      {
        environment.enableAllTerminfo = true;
        environment.systemPackages = with pkgs; [
          curl
          file
          duf
          dust
          dig
          zip
          unzip
          p7zip
        ];
      };
  };
}
