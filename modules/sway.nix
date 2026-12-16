{
  pkgs,
  shared,
  ...
}:

{
  # The nixpkgs module wires the session, PAM for swaylock and the portals:
  # xdg-desktop-portal-gtk for file chooser/OpenURI, wlr for screencast and
  # screenshots. Do not install xdg-desktop-portal-gnome here. The screencast
  # picker is slurp (monitors) and wmenu (windows), both in extraPackages.
  programs = {
    sway = {
      enable = true;
      wrapperFeatures.gtk = true;

      # The sway wrapper sets XDG_CURRENT_DESKTOP, but greetd's --cmd path
      # bypasses the session file and leaves XDG_SESSION_TYPE unset.
      extraSessionCommands = "export XDG_SESSION_TYPE=wayland";

      # Defaults minus pulseaudio; we use PipeWire.
      extraPackages = with pkgs; [
        brightnessctl
        foot
        grim
        networkmanagerapplet
        slurp
        swayidle
        swaylock
        wdisplays
        wmenu
        xarchiver
      ];
    };

    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
      ];
    };
  };

  services = {
    greetd = {
      enable = true;
      useTextGreeter = true;
      settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
    };

    blueman.enable = true;
    gvfs.enable = true;
    tumbler.enable = true;
  };

  # greetd reuses the login PAM stack, which already unlocks the keyring at login.
  # swaylock has its own service, so it needs the same treatment.
  security.pam.services.swaylock.enableGnomeKeyring = true;

  # The sway module already picks gtk for file chooser/OpenURI and wlr for
  # screencast/screenshots. gnome-keyring also ships a Secret portal; route it
  # explicitly or the gtk default leaves it unused.
  xdg.portal = {
    enable = true;
    config.sway."org.freedesktop.impl.portal.Secret" = "gnome-keyring";
  };

  # Chromium/Electron apps pick up the Wayland backend from this.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  home-manager.users.${shared.username} = {
    xdg.configFile."sway/config".source = ./sway/config;
    xdg.configFile."sway/wallpaper.png".source = ./sway/wallpaper.png;

    # The tray resolves nm-applet's icon names from its own share dir.
    xdg.systemDirs.data = [ "${pkgs.networkmanagerapplet}/share" ];
    xdg.mimeApps.defaultApplications."inode/directory" = "thunar.desktop";

    programs.i3status-rust = {
      enable = true;
      bars.default = {
        icons = "awesome7";
        theme = "native";
        blocks = [
          {
            block = "net";
            device = "^wl.*";
            interval = 5;
            format = " $icon $ssid ";
            inactive_format = " $icon off ";
            missing_format = "";
          }
          {
            block = "custom";
            command = ''printf '{"icon":"bluetooth","text":"%s"}' "$(bluetoothctl devices Connected | sed 's/^Device [^ ]* //' | paste -sd ', ' -)"'';
            interval = 30;
            json = true;
          }
          { block = "sound"; }
          { block = "backlight"; }
          {
            block = "battery";
            interval = 30;
          }
          {
            block = "time";
            interval = 10;
            format = " $timestamp.datetime(f:'%a %d %b %H:%M') ";
          }
        ];
      };
    };

    services.mako.enable = true;
    services.polkit-gnome.enable = true;
    services.swayidle = {
      enable = true;
      timeouts = [
        {
          timeout = 300;
          command = "${pkgs.swaylock}/bin/swaylock -f";
        }
        {
          timeout = 600;
          command = "${pkgs.sway}/bin/swaymsg 'output * power off'";
          resumeCommand = "${pkgs.sway}/bin/swaymsg 'output * power on'";
        }
      ];
      events.before-sleep = "${pkgs.swaylock}/bin/swaylock -f";
    };

    home.packages = with pkgs; [
      libnotify
      playerctl
    ];
  };
}
