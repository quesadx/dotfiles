{
  pkgs,
  shared,
  host,
  ...
}:

{
  # --- Nix ---
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    optimise = {
      automatic = true;
      dates = [ "03:00" ];
    };

    gc = {
      automatic = false;
      options = "--delete-older-than 30d";
    };
  };

  nixpkgs.config.allowUnfree = true;

  # --- Home Manager ---
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit shared host; };

    users.${shared.username}.imports = [ ./home.nix ];
  };

  # --- Boot ---
  boot = {
    kernelPackages = pkgs.linuxPackages_zen;
    loader.systemd-boot.enable = true;
    loader.timeout = 4;
    loader.efi.canTouchEfiVariables = true;
    plymouth.enable = false;
  };

  system.stateVersion = "26.11";

  # --- Memory ---
  # 50% + zstd are the NixOS defaults; disk swap is the fallback (priority -1).
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  boot.kernel.sysctl = {
    # Prefer compressing anonymous pages into zram over dropping page cache.
    "vm.swappiness" = 100;
    # zram does random 4K reads; multi-page readahead just burns CPU.
    "vm.page-cluster" = 0;
  };

  # --- Hardware ---
  hardware = {
    bluetooth.enable = true;
    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        mesa
        libva
        libva-vdpau-driver
        libvdpau-va-gl
      ];
    };
  };

  # pkexec (used by EAC setup) rejects a SHELL that is not listed in /etc/shells.
  programs.zsh.enable = true;

  # --- User ---
  users.users.${shared.username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = shared.userDescription;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "render"
      "audio"
      "docker"
      "kvm"
      "libvirtd"
      "dialout"
    ];
  };

  # --- Packages ---
  environment.localBinInPath = true;

  environment.systemPackages = with pkgs; [
    btop
    helix
    wget
    curl
    jq
    yq-go
    ripgrep
    fd
    tree
    pciutils
    usbutils
    tealdeer
    libsecret
    dnsmasq
    unzip
    unrar
    p7zip
  ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      gcc.cc.lib
      zlib
      openssl
    ];
  };

  # --- Networking ---
  networking = {
    networkmanager.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [
        8080
        9999
        24800
      ];
    };
  };

  # --- Virtualization ---
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      bip = "192.168.30.1/24";
      "default-address-pools" = [
        {
          base = "10.10.0.0/16";
          size = 24;
        }
      ];
    };
  };

  # --- Security ---
  security = {
    polkit.enable = true;
    rtkit.enable = true;
    pam.services.login.enableGnomeKeyring = true;
    sudo.wheelNeedsPassword = false;
  };

  # --- Services ---
  services = {
    gnome.gnome-keyring.enable = true;
    flatpak.enable = true;
    fwupd.enable = true;
    dbus.implementation = "broker";
    irqbalance.enable = true;

    udev.extraRules = ''
      # Switch homebrew USB (GoldLeaf, nxlink, NXDT)
      SUBSYSTEM=="usb", ATTR{idVendor}=="057e", ATTR{idProduct}=="3000", MODE="0666", TAG+="uaccess"
      # SysDVR USB mode (presents as Android fastboot)
      SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", ATTR{idProduct}=="4ee0", MODE="0666", TAG+="uaccess"
    '';

    openssh = {
      enable = true;
      settings.PermitRootLogin = "no";
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 30d --keep 5";
  };

  systemd = {
    services.NetworkManager-wait-online.enable = false;

    # EAC's Linux setup installs its service into these FHS paths.
    tmpfiles.rules = [
      "d /usr/lib/systemd/system 0755 root root -"
      "d /usr/local/bin 0755 root root -"
    ];

    # oomd only acts on slices explicitly marked for it (Fedora-style defaults).
    oomd = {
      enable = true;
      enableRootSlice = true;
      enableUserSlices = true;
    };

    # Last resort: swap > 90% also triggers a cgroup kill, not the kernel OOM killer.
    slices."-".sliceConfig.ManagedOOMSwap = "kill";
  };

  # --- Fonts ---
  fonts.packages = with pkgs; [
    ibm-plex
    nerd-fonts.symbols-only
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    font-awesome
  ];

  # --- Locale ---
  time.timeZone = shared.timeZone;
  i18n = {
    defaultLocale = shared.locale;
    extraLocaleSettings = {
      LC_ADDRESS = shared.regionalLocale;
      LC_IDENTIFICATION = shared.regionalLocale;
      LC_MEASUREMENT = shared.regionalLocale;
      LC_MONETARY = shared.regionalLocale;
      LC_NAME = shared.regionalLocale;
      LC_NUMERIC = shared.regionalLocale;
      LC_PAPER = shared.regionalLocale;
      LC_TELEPHONE = shared.regionalLocale;
      LC_TIME = shared.regionalLocale;
    };
  };
}
