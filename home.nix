{ lib, pkgs, ... }:
{
  imports = [ ./development.nix ];

  home.stateVersion = "27.05";

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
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
      ls() {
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

  dconf.settings = {
    "org/gnome/shell".enabled-extensions = [ pkgs.gnomeExtensions.appindicator.extensionUuid ];
    "org/gnome/desktop/input-sources".sources = [
      (lib.hm.gvariant.mkTuple [
        "xkb"
        "us"
      ])
      (lib.hm.gvariant.mkTuple [
        "ibus"
        "libpinyin"
      ])
    ];
  };
}
