{
  pkgs,
  shared,
  ...
}:

{
  imports = [ ./desktop-apps.nix ];

  # --- GNOME ---
  services = {
    displayManager = {
      gdm.enable = true;
      autoLogin = {
        enable = true;
        user = shared.username;
      };
    };

    desktopManager.gnome.enable = true;
    gnome.core-apps.enable = true;
    gnome.core-developer-tools.enable = false;
    gnome.games.enable = false;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
  };

  security.pam.services.gdm.enableGnomeKeyring = true;

  environment.systemPackages = with pkgs.gnomeExtensions; [
    caffeine
    luminus-desktop
    appindicator
  ];

  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-user-docs
    gnome-weather
    gnome-contacts
    epiphany
    gnome-maps
    gnome-connections
  ];

  # --- GNOME user settings ---
  home-manager.users.${shared.username} = {
    dconf.settings = {
      "org/gnome/shell".enabled-extensions = [
        "appindicatorsupport@rgcjonas.gmail.com"
        "caffeine@patapon.info"
        "luminus-desktop@dikasp.gitlab"
      ];

      "org/gnome/shell/extensions/appindicator".legacy-tray-enabled = false;

      "org/gnome/shell/extensions/caffeine" = {
        restore-state = true;
        enable-fullscreen = false;
      };

      "org/gnome/desktop/input-sources" = {
        show-all-sources = true;
        xkb-options = [ "compose:rwin" ];
      };

      "org/gnome/desktop/wm/keybindings" = {
        maximize = [ "<Super>F" ];
        minimize = [ "<Super>D" ];
        close = [ "<Super>Q" ];
        switch-to-workspace-left = [ "<Super>h" ];
        switch-to-workspace-right = [ "<Super>l" ];
      };

      "org/gnome/settings-daemon/plugins/power".power-button-action = "nothing";

      "org/gnome/settings-daemon/plugins/media-keys" = {
        home = [ "<Super>e" ];
        www = [ "<Super>b" ];
        control-center = [ "<Super>i" ];
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        ];
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        binding = "<Super>t";
        command = "kgx";
        name = "gnome-console";
      };

      "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";
      "org/gnome/desktop/sound".event-sounds = false;
    };
  };
}
