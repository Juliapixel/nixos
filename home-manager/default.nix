{
  pkgs,
  lib,
  config,
  noctalia,
  ...
}:
{
  imports = [
    ./niri.nix
    ./noctalia.nix
  ];

  home = {
    username = "julia";
    homeDirectory = "/home/julia";
    stateVersion = "25.05";
  };

  programs = {
    btop = {
      enable = true;
      settings = {
        color_theme = "${pkgs.btop}/share/btop/themes/tokyo-night.theme";
        proc_gradient = false;
        update_ms = 1000;
        proc_per_core = true;
      };
    };

    git = {
      enable = true;
      signing = {
        format = "ssh";
        signByDefault = true;
        key = "${config.home.homeDirectory}/.ssh/id_ed25519";
      };
      lfs.enable = true;
      settings = {
        user.email = "git@juliapixel.com";
        user.name = "Juliapixel";
        init.defaultBranch = "main";
      };
    };

    kitty = {
      enable = true;
      font.package = pkgs.source-code-pro;
      font.name = "Source Code Pro";
      themeFile = "ayu_mirage";
      settings = {
        background_blur = 1;
        background_opacity = 0.95;
      };
    };

    starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        format = lib.concatStrings [
          "$username"
          "$hostname"
          "$directory"
          "$git_branch"
          "$git_status"
          "$git_state"
          "$character"
        ];

        directory = {
          style = "bold blue";
          truncate_to_repo = false;
          truncation_symbol = "…/";
        };

        git_branch = {
          style = "purple";
          format = "[$branch(:$remote_branch)]($style) ";
        };

        git_status = {
          format = "$all_status$ahead_behind";
          diverged = "[$ahead_count⇅$behind_count](green) ";
          ahead = "[$count↑](green) ";
          behind = "[$count↓](green) ";
          modified = "[$count!](yellow) ";
          staged = "[$count+](yellow) ";
          conflicted = "[$count=](red) ";
          renamed = "[$count»](yellow) ";
          untracked = "[$count?](yellow) ";
          stashed = "[$count*](green) ";
          deleted = "[$count✕](red) ";
        };

        nix_shell = {
          format = "[$symbol]($style) ";
          style = "cyan";
          symbol = "✶ ";
          heuristic = true;
        };

        hostname = {
          ssh_only = true;
          style = "bold green";
          format = "[@$hostname ]($style)";
        };

        username = {
          style_user = "bold green";
          style_root = "bold red";
          format = "[$user]($style)";
        };
      };
    };

    zsh = {
      enable = true;

      history.path = "/dev/null";
      history.size = 1000;

      oh-my-zsh.enable = true;

      enableCompletion = true;
      plugins = [
        {
          name = "zsh-syntax-highlighting";
          file = "zsh-syntax-highlighting.zsh";
          src = pkgs.fetchFromGitHub {
            owner = "zsh-users";
            repo = "zsh-syntax-highlighting";
            rev = "0.8.0";
            sha256 = "iJdWopZwHpSyYl5/FQXEW7gl/SrKaYDEtTH9cGP7iPo=";
          };
        }
      ];
    };
  };

  home.pointerCursor = {
    package = pkgs.kdePackages.breeze;
    name = "breeze_cursors";
    x11.enable = true;
    gtk.enable = true;
  };

  gtk = {
    enable = true;
    gtk4.theme = config.gtk.theme;
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3";
    };
    iconTheme = {
      package = pkgs.kdePackages.breeze-icons;
      name = "breeze-dark";
    };
    colorScheme = "dark";
  };

  qt = {
    # this breaks kde for some reason???
    enable = false;
    platformTheme.name = "gtk";
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      let
        splat =
          app: mimes:
          pkgs.lib.listToAttrs (
            map (m: {
              name = m;
              value = app;
            }) mimes
          );
      in
      {
        "inode/directory" = "org.kde.dolphin.desktop";
        "video/*" = "mpv.desktop";
      }
      // splat "firefox.desktop" [
        "applications/x-www-browser"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/chrome"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
        "application/x-extension-htm"
        "application/x-extension-html"
        "application/x-extension-shtml"
        "application/xhtml+xml"
        "application/x-extension-xhtml"
        "application/x-extension-xht"
        "application/pdf"
      ]
      // splat "org.kde.ark.desktop" [
        "application/x-7z-compressed"
        "application/x-compressed-tar"
        "application/x-xz-compressed-tar"
      ];
  };

  xdg.portal = {
    enable = true;
    config = {
      niri = {
        "default" = [ "gnome" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
      };
    };
    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
  };
}
