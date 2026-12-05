{
  den.aspects.system.security.hardening = {
    nixos =
      { pkgs, ... }:
      {
        # Disable OpenSSH daemon on all hosts (replaced by Tailscale SSH).
        services.openssh.enable = false;

        # Kernel module blacklisting to mitigate Dirty Frag LPE vulnerabilities.
        boot.blacklistedKernelModules = [
          "esp4"
          "esp6"
          "rxrpc"
        ];

        boot.extraModprobeConfig = ''
          install esp4 ${pkgs.coreutils}/bin/false
          install esp6 ${pkgs.coreutils}/bin/false
          install rxrpc ${pkgs.coreutils}/bin/false
        '';
      };
  };
}
