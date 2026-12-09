{
  pkgs,
  shared,
  delta,
  ...
}:

{
  home-manager.users.${shared.username} = {
    dconf.enable = true;

    home.packages = with pkgs; [
      adwaita-icon-theme
      glib
      gnome-control-center
      gtk3
      wl-clipboard
      xournalpp
      deskflow
      delta
    ];

    programs.firefox = {
      enable = true;
      package = pkgs.firefox-devedition;
      policies.ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
        };
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
        };
      };
    };

    programs.chromium = {
      enable = true;
      extensions = [
        { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; }
        { id = "nngceckbapebfimnlniiiahkandclblb"; }
      ];
    };

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "text/html" = "chromium-browser.desktop";
        "application/xhtml+xml" = "chromium-browser.desktop";
        "x-scheme-handler/http" = "chromium-browser.desktop";
        "x-scheme-handler/https" = "chromium-browser.desktop";
      };
    };

    programs.zed-editor = {
      enable = true;
      enableMcpIntegration = true;

      userSettings = {
        auto_save = "on_focus_change";
        project_panel.flatten_directories = false;
        theme = {
          mode = "system";
          light = "One Light";
          dark = "One Dark";
        };
      };

      extensions = [
        "java"
        "dockerfile"
        "sql"
        "nix"
        "prisma"
        "docker-compose"
        "ini"
        "pylsp"
        "xml"
        "zedokai"
        "codebook"
        "colored-zed-icons-theme"
      ];

      extraPackages = with pkgs; [
        nixd
        nil
      ];
    };

    programs.vscode = {
      enable = true;
      profiles.default = {
        extensions = with pkgs.vscode-extensions; [
          esbenp.prettier-vscode
          ecmel.vscode-html-css
          humao.rest-client
          vscjava.vscode-java-pack
          james-yu.latex-workshop
          bbenoist.nix
          ms-vscode.live-server
          christian-kohler.path-intellisense
          christian-kohler.npm-intellisense
          mikestead.dotenv
          formulahendry.auto-rename-tag
          formulahendry.auto-close-tag
          shardulm94.trailing-spaces
          prisma.prisma
          pkief.material-icon-theme
          rust-lang.rust-analyzer
          tauri-apps.tauri-vscode
        ];

        userSettings = {
          "workbench.activityBar.location" = "top";
          "workbench.sideBar.location" = "right";
          "workbench.iconTheme" = "material-icon-theme";
          "editor.minimap.enabled" = false;
          "window.commandCenter" = false;
          "editor.defaultFormatter" = "esbenp.prettier-vscode";
          "files.autoSave" = "onFocusChange";
          "editor.linkedEditing" = true;
          "workbench.editor.scrollToSwitchTabs" = true;
          "workbench.editor.wrapTabs" = true;
          "explorer.confirmDelete" = false;
          "explorer.confirmDragAndDrop" = false;
          "workbench.startupEditor" = "none";
          "git.openRepositoryInParentFolders" = "always";
          "git.enableSmartCommit" = true;
          "git.autofetch" = true;
          "chat.viewSessions.orientation" = "stacked";
          "editor.fontFamily" = "'IBM Plex Mono', monospace";
          "sqldeveloper.telemetry.enabled" = false;
        };
      };
    };
  };
}
