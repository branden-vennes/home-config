{ pkgs, ... }:

let
  username = "branden";
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  homeDirectory = if isLinux then "/home/branden" else "/Users/branden";
in {
  home.username = username;
  home.homeDirectory = homeDirectory;

  home.stateVersion = "26.05";
  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    # CLIs
    git
    git-machete
    gh
    tmux
    zsh
    starship
    tree-sitter
    ripgrep
    claude-code
    glow
    tealdeer
    coursier

    # Builds
    scala-cli
    nodejs_22
    jdk25
    maven

    # Language Servers
    nil
    emmylua-ls
    lombok
    jdt-language-server
    nil
    vtsls
    vue-language-server
    metals

    # Apps
    kitty
    slack

    # Music
    kew
    psst
    spotify

    # Fonts
    nerd-fonts.iosevka

    # Custom Scripts

    (
      pkgs.symlinkJoin {
        name = "coursier";
        paths = with pkgs; [
          coursier

          (writeShellScriptBin "coursier" ''
            cs "$@"
          '')
        ];
      }
    )
  ] ++ (if isLinux then with pkgs; [ openvpn3 ] else []);

  home.file = {};

  home.sessionVariables = with pkgs; {
    JDTLS_JVM_ARGS = "-javaagent:${lombok.outPath}/share/java/lombok.jar";
    JDTLS_PATH = "${jdt-language-server.outPath}/bin/jdtls";

    JAVA_HOME = "${jdk25.outPath}";

    BKT_CONFIG_DIR = "$HOME/.config/bkt";

    VUE_LS_PATH = "${vue-language-server}/lib/language-tools/packages/language-server";

    GIT_EDITOR = "nvim";
    GIT_MACHETE_EDITOR = "nvim";
  };

  home.shellAliases = {
    "gmsl" = "git machete status --list-commits-with-hashes";
    "gms" = "git machete status";
  };

  programs.home-manager.enable = true;

  programs.tmux = {
    enable = true;
    keyMode = "vi";
    shell = "${pkgs.zsh}/bin/zsh";
    extraConfig = ''
      set -g status-left-length 40
      set -g status-style bg=default

      set -as terminal-features 'xterm-kitty:cstyle'
      set -g default-terminal "tmux-256color"
      set -ga terminal-overrides '*:Ss=\E[%p1%d q:Se=\E[ q'
    '';
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history.size = 10000;

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
      theme = "lambda";
    };

    profileExtra = ''
      # Nix
      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      fi
      # End Nix
    '';
  };

  programs.starship = import ./starship.nix;

  programs.kitty = {
    enable = true;

    font = {
      name = "GoMono Nerd Font";
      size = 14;
    };

    autoThemeFiles = {
      light = "3024_Day";
      dark = "3024_Night";
      noPreference = "3024_Day";
    };

    shellIntegration = {
      mode = "no-cursor";

      enableZshIntegration = true;
    };

    settings = {
      cursor_shape = "block";
      cursor_blink_interval = "1 ease-in-out";
    };
  } // (
    if isLinux
    then {
      settings = {
        linux_display_server = "x11";
      };
    }
    else {}
  );

  programs.neovim = with pkgs; import ./neovim.nix {
    inherit vimPlugins;
    inherit awesomeNeovimPlugins;
    inherit lombok;
    inherit homeDirectory;

    strings = lib.strings;

    custom-plugins = {
      intellij-lsp-nvim = pkgs.vimUtils.buildVimPlugin {
        name = "intellij-lsp-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "JetBrains";
          repo = "intellij-lsp.nvim";
          rev = "4e0ec7eda088dbf3e183107867d78cb4a4e31d1b";
          sha256 = "sha256-fZLei3SoJWCY6TMYP8hgNlxIuEe/gw35BfibcSjrkMU=";
        };
      };

      christmas-nvim = pkgs.vimUtils.buildVimPlugin {
        name = "christmas-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "ChaseRensberger";
          repo = "christmas.nvim";
          rev = "3618d70e37c0c0b3d09b083e7ac2340c74532767";
          sha256 = "jKv0IHai9JOsfD74AZefC5TpMsf2cfNOz0OOpRbSALw=";
        };
      };

      nord-light-nvim = pkgs.vimUtils.buildVimPlugin {
        name = "nord-light-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "nord-light";
          repo = "neovim";
          rev = "1170dd2b87b5f24da8520b1e2fb2575e3af43365";
          sha256 = "oVjQucbo8CvCQDoWhaocoJ4IXKOtDR4uVnTNjav/e+0=";
        };
      };
    };
  };

  programs.firefox = {
    enable = true;

    profiles.default = {
      extensions = {
        packages = with pkgs.firefoxAddons; [
          pkgs.firefoxAddons."1password-x-password-manager"
          darkreader
          ublock-origin
          kagi-search-for-firefox
        ];
      };

      settings = {
        "browser.startup.homepage" = "https://glance.branden.cafe";
      };
    };
  } // (
    if isLinux
    then {}
    else {
      configPath = "Library/Application Support/org.nixos.firefox";
    }
  );

  programs.gh = {
    enable = true;
    settings = {
      pager = "cat";
      git_protocol = "https";
      editor = "nvim";
      prompt = "enabled";
      prefer_editor_prompt = "disabled";
      aliases = {
        co = "pr checkout";
      };
      spinner = "enabled";
    };
  };
}
