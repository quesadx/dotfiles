{
  pkgs,
  shared,
  ...
}:

{
  # The nixpkgs module wires the session, PAM for swaylock and the portals:
  # xdg-desktop-portal-gtk for file chooser/OpenURI, wlr for screencast and
  # screenshots. Do not install xdg-desktop-portal-gnome here.
  programs.sway = {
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
      slurp
      swayidle
      swaylock
      wmenu
    ];
  };

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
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
