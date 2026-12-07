{
  pkgs,
  shared,
  ...
}:

{
  # Niri + greetd. The nixpkgs module wires the session, portals and keyring.
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd ${pkgs.niri}/bin/niri-session";
  };

  # greetd reuses the login PAM stack, which already unlocks the keyring at login.
  # swaylock has its own service, so it needs the same treatment.
  security.pam.services.swaylock.enableGnomeKeyring = true;

  home-manager.users.${shared.username} = {
    wayland.windowManager.niri = {
      enable = true;

      settings = {
        input.touchpad = {
          tap = { };
          dwt = { };
          natural-scroll = { };
        };

        screenshot-path = "~/Pictures/Screenshots/%Y-%m-%d %H-%M-%S.png";

        binds = {
          # Launchers and session
          "Mod+Return" = { spawn = [ "foot" ]; };
          "Mod+D" = { spawn = [ "fuzzel" ]; };
          "Super+Alt+L" = {
            _props.allow-inhibiting = false;
            spawn = [ "swaylock" ];
          };
          "Mod+Shift+E" = { quit = { }; };
          "Mod+Shift+Slash" = { show-hotkey-overlay = { }; };
          "Mod+Shift+P" = { power-off-monitors = { }; };

          # Windows and columns
          "Mod+Q" = { close-window = { }; };
          "Mod+O" = { toggle-overview = { }; };
          "Mod+V" = { toggle-window-floating = { }; };
          "Mod+F" = { maximize-column = { }; };
          "Mod+Shift+F" = { fullscreen-window = { }; };
          "Mod+R" = { switch-preset-column-width = { }; };
          "Mod+Left" = { focus-column-left = { }; };
          "Mod+Down" = { focus-window-down = { }; };
          "Mod+Up" = { focus-window-up = { }; };
          "Mod+Right" = { focus-column-right = { }; };
          "Mod+Ctrl+Left" = { move-column-left = { }; };
          "Mod+Ctrl+Down" = { move-window-down = { }; };
          "Mod+Ctrl+Up" = { move-window-up = { }; };
          "Mod+Ctrl+Right" = { move-column-right = { }; };
          "Mod+Page_Down" = { focus-workspace-down = { }; };
          "Mod+Page_Up" = { focus-workspace-up = { }; };
          "Mod+Ctrl+Page_Down" = { move-column-to-workspace-down = { }; };
          "Mod+Ctrl+Page_Up" = { move-column-to-workspace-up = { }; };

          # Screenshots: clipboard + ~/Pictures/Screenshots
          "Print" = { screenshot = { }; };
          "Ctrl+Print" = { screenshot-screen = { }; };
          "Alt+Print" = { screenshot-window = { }; };

          # Laptop keys
          "XF86AudioRaiseVolume" = {
            _props.allow-when-locked = true;
            spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ -l 1.0";
          };
          "XF86AudioLowerVolume" = {
            _props.allow-when-locked = true;
            spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
          };
          "XF86AudioMute" = {
            _props.allow-when-locked = true;
            spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          };
          "XF86MonBrightnessUp" = {
            _props.allow-when-locked = true;
            spawn = [ "brightnessctl" "set" "+10%" ];
          };
          "XF86MonBrightnessDown" = {
            _props.allow-when-locked = true;
            spawn = [ "brightnessctl" "set" "10%-" ];
          };
          "XF86AudioPlay" = { spawn-sh = "playerctl play-pause"; };
          "XF86AudioNext" = { spawn-sh = "playerctl next"; };
          "XF86AudioPrev" = { spawn-sh = "playerctl previous"; };
        };
      };
    };

    programs.foot.enable = true;
    programs.fuzzel.enable = true;
    programs.swaylock.enable = true;

    services.mako.enable = true;
    services.polkit-gnome.enable = true;
    services.swayidle = {
      enable = true;
      timeouts = [
        {
          timeout = 300;
          command = "swaylock -f";
        }
      ];
      events.before-sleep = "swaylock -f";
    };

    home.packages = with pkgs; [
      brightnessctl
      playerctl
    ];
  };
}
