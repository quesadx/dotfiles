{
  config,
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    ../modules/desktop-apps.nix
    ../modules/sway.nix
    ../modules/development.nix
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  networking.hostName = "hp-445-g10";

  # --- Hardware ---
  boot.initrd.availableKernelModules = [
    "xhci_pci_renesas"
    "nvme"
    "xhci_pci"
    "usb_storage"
    "sd_mod"
  ];

  boot.kernelModules = [ "kvm-amd" ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/d822c6a3-3b6c-4045-aad3-bc5c5cf45784";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/760A-F162";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/7ec866fd-97f4-4233-ba0b-d9ea77086dc8"; }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # --- Laptop ---
  console.keyMap = "la-latin1";
  hardware.bluetooth.powerOnBoot = true;

  services = {
    fstrim.enable = true;
    libinput.enable = true;
    logind.settings.Login = {
      HandlePowerKey = "ignore"; # power button does nothing
      # Closing the lid must not suspend background work.
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
    };
    power-profiles-daemon.enable = true;
  };
}
