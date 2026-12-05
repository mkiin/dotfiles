{ lib, ... }:
{
  # This machine resumes reliably through modern standby, while S3/deep is
  # intermittent. Keep the sleep-mode choice local to this host.
  boot.kernelParams = [
    "pm_async=off"
    "mem_sleep_default=s2idle"
  ];

  powerManagement.cpuFreqGovernor = lib.mkDefault "performance";
  services.tuned.ppdSettings.main.default = "performance";
}
