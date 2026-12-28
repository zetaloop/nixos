{ lib, pkgs, ... }:
{
  imports = [ ./development.nix ];

  home.stateVersion = "27.05";

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  home.file.".config/monitors.xml" = {
    source = ./hosts/delta/monitors.xml;
    force = true;
  };

  home.packages = with pkgs; [
    aria2
    ast-grep
    btop
    cloudflared
    delta
    difftastic
    eza
    fastfetch
    fd
    file
    jq
    pciutils
    ripgrep
    sqlite
    tmux
    unzip
    usbutils
    wayland-utils
    wget
    witr
    yq-go
    zip
    _7zz

    ffmpeg
    imagemagick
    mediainfo
    pandoc
    poppler-utils
    qpdf
    tectonic
    texlab
    yt-dlp
  ];

  home.file.".local/bin/7z".source = lib.getExe pkgs._7zz;

  # Git writes --global to the read-only XDG config if ~/.gitconfig is absent.
  home.activation.gitConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [[ ! -e "$HOME/.gitconfig" ]]; then
      run touch "$HOME/.gitconfig"
    fi
  '';

  programs.git = {
    enable = true;
    package = null;
    lfs.enable = true;
    ignores = [
      "/.claude/settings.local.json"
      ".DS_Store"
    ];
    settings = {
      user = {
        name = "zetaloop";
        email = "zetaloop@outlook.com";
      };
      init.defaultBranch = "main";
      core.quotepath = false;
      credential = lib.genAttrs [ "https://github.com" "https://gist.github.com" ] (_: {
        helper = [
          ""
          "!gh auth git-credential"
        ];
      });
      interactive.diffFilter = "delta --color-only";
      pager = {
        diff = "delta --color-only --paging=never";
        show = "delta --color-only --paging=never";
        log = "delta --color-only --paging=never";
        difftool = false;
      };
    };
  };

  programs.mergiraf = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.neovim = {
    enable = true;
    vimAlias = true;
  };

  programs.ghostty = {
    enable = true;
    settings = {
      theme = "light:One Half Light,dark:One Half Dark";
      font-family = "Maple Mono Normal NF CN";
      background-opacity = 0.8;
      background-blur = true;
      window-theme = "ghostty";
      gtk-titlebar-style = "tabs";
      window-width = 120;
      window-height = 30;
      window-padding-x = 6;
      window-padding-y = 1;
      window-padding-balance = true;
      window-padding-color = "extend";
      window-new-tab-position = "end";
      shell-integration-features = "sudo,ssh-env";
      copy-on-select = false;
      selection-clear-on-copy = true;
      keybind = [
        "performable:ctrl+c=copy_to_clipboard"
        "ctrl+v=paste_from_clipboard"
        "ctrl+t=new_tab"
        "ctrl+w=close_surface"
      ];
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = false;
    autosuggestion.enable = true;
    envExtra = ''
      typeset -U path fpath
      setopt interactivecomments
      unsetopt equals nomatch

      alias repo='cd ~/Repo'
      alias lib='cd ~/Lib'
      alias open=xdg-open
      alias cls=clear
      alias clip=wl-copy
      alias no=gnome-text-editor
      o() { open "''${@:-.}"; }
      c() { code "''${@:-.}"; }

      alias s=ls
      function ls {
        if (( ''${argv[(I)--stdin]} )); then
          eza --group-directories-first --classify=auto "$@"
        else
          eza --stdin --group-directories-first --classify=auto "$@" <<< .
        fi
      }
    '';
    initContent = lib.mkAfter ''
      unalias ls
      setopt autocd extendedglob
      bindkey -e
      bindkey '^[[1;5D' backward-word
      bindkey '^[[1;5C' forward-word
      bindkey '^H' backward-kill-word
      bindkey '^[[3;5~' kill-word
      eval "$(${pkgs.zsh-patina}/bin/zsh-patina activate)"
    '';
  };

  systemd.user =
    let
      light = "07:00";
      dark = "17:30";
    in
    {
      services.color-scheme.Service = {
        Type = "oneshot";
        ExecStart = pkgs.writeShellScript "color-scheme" ''
          printf -v now '%(%H:%M)T'
          if [[ $now < ${light} || ! $now < ${dark} ]]; then
            scheme=prefer-dark
          else
            scheme=default
          fi
          ${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface color-scheme "$scheme"
        '';
      };
      timers.color-scheme = {
        Unit.PartOf = [ "graphical-session.target" ];
        Install.WantedBy = [ "graphical-session.target" ];
        Timer = {
          OnActiveSec = 0;
          OnCalendar = [
            light
            dark
          ];
          AccuracySec = "1s";
        };
      };
    };

  dconf.settings = {
    "org/gnome/shell" = {
      always-show-log-out = true;
      enabled-extensions = [
        pkgs.gnomeExtensions.appindicator.extensionUuid
        "cat-cursor@catcursor.space"
      ];
    };
    "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = [
      "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal/"
    ];
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
      name = "打开终端";
      command = "xdg-terminal-exec";
      binding = "<Super>r";
    };
    "org/gnome/desktop/wm/keybindings" = {
      switch-input-source = [ "<Control>space" ];
      switch-input-source-backward = [ ];
    };
    "org/gnome/desktop/input-sources".sources = [
      (lib.hm.gvariant.mkTuple [
        "xkb"
        "us"
      ])
      (lib.hm.gvariant.mkTuple [
        "ibus"
        "rime"
      ])
    ];
  };
}
