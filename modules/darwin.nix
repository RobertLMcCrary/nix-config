{ pkgs, lib, ... }:
{
  nixpkgs.config.allowUnfree = true;

  environment.systemPath = [
    "/opt/homebrew/bin"
    "/usr/local/bin"
  ];

  # GUI apps (launched from Finder/Dock) don't inherit the shell PATH — and
  # nushell is the login shell, which most apps' "ask the login shell" fallback
  # can't parse — so they'd otherwise see only /usr/bin:/bin:/usr/sbin:/sbin.
  # Put Homebrew's node/npm and ~/.local/bin on launchd's user PATH.
  launchd.user.envVariables.PATH = lib.concatStringsSep ":" [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    "/Users/robertmccrary/.local/bin"
    "/Users/robertmccrary/.config/emacs/bin" # doom
    "/usr/local/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];

  # Most CLI dev tools (direnv, git, LSPs, ...) live in modules/home/*.nix
  # via home-manager, reproducible on NixOS/Linux too. A few tools are kept
  # on Homebrew here by choice (faster-moving CLIs, or things that don't
  # need to exist on the NixOS laptop) — modules/home/packages.nix installs
  # the Nix equivalents of these on Linux only, so they still exist there.
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Keep "none": cool-retro-term, pidgin, gotop, htop, iftop, helix,
      # gplugin, ninja, etc. are intentionally left as manually-managed
      # Homebrew installs, not declared below. "zap"/"uninstall" would
      # remove all of them on the next activation since this config
      # doesn't know about them.
      cleanup = "none";
    };
  };

  # Claude Code and Codex come from the casks below; other agent harnesses
  # (Gemini CLI, opencode, MCP servers) are installed by hand.
  homebrew.taps = [
    "sourcegraph/src-cli"
    "supabase/tap"
  ];

  homebrew.brews = [
    "dbmate"
    "elixir"
    "ffmpeg"
    "flyctl"
    "mkcert"
    "neovim"
    "node"
    "openjdk@21"
    "postgresql@18"
    "tokei"
    "typst"
    "whisper-cpp"
    "yt-dlp"
    # Homebrew refuses untrusted third-party formulae on a fresh machine.
    {
      name = "sourcegraph/src-cli/src-cli";
      trusted = true;
    }
    {
      name = "supabase/tap/supabase";
      trusted = true;
    }
  ];

  homebrew.casks = [
    "dotnet-sdk"
    "claude-code@latest"
    "codex"
    "ngrok"
    # Third-party tap: full name + trusted, or a fresh machine refuses it.
    {
      name = "nolight132/tap/sonora";
      trusted = true;
    }
    "emacs-app" # GUI + native compilation; doom wants this over the formula
    "font-meslo-lg-nerd-font"
    "font-symbols-only-nerd-font" # doom nerd-icons
    "ghostty"
  ];

  # primary user
  system.primaryUser = "robertmccrary";

  system.defaults = {
    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.2;
      show-recents = false;
      minimize-to-application = true;
      orientation = "bottom";
      tilesize = 26;
      magnification = true;
      largesize = 85;
      wvous-br-corner = 1; # bottom-right hot corner off (default is Quick Note)
    };

    finder = {
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXDefaultSearchScope = "SCcf"; # search current folder by default
      FXPreferredViewStyle = "clmv"; # column view
    };

    NSGlobalDomain = {
      KeyRepeat = 1;
      InitialKeyRepeat = 10;
      ApplePressAndHoldEnabled = false;
      AppleInterfaceStyle = "Dark";
      "com.apple.swipescrolldirection" = false; # natural scrolling off
      NSTableViewDefaultSizeMode = 3; # large sidebar icons
    };

    ".GlobalPreferences"."com.apple.mouse.scaling" = 0.6875;

    WindowManager = {
      StandardHideDesktopIcons = true;
      HideDesktop = true;
      EnableTiledWindowMargins = false;
    };

    menuExtraClock.ShowSeconds = true;

    controlcenter = {
      Sound = true;
      FocusModes = true;
      Bluetooth = true;
    };

    # Settings with no dedicated nix-darwin option.
    CustomUserPreferences = {
      NSGlobalDomain = {
        "com.apple.scrollwheel.scaling" = 0.215;
        UIPreferredContentSizeCategoryName = "UICTContentSizeCategoryAccessibilityXL"; # text size
        NSGlassTintAmount = 0.3; # Liquid Glass tint
      };
      "com.apple.finder" = {
        FXPreferredGroupBy = "Date Added";
        FXArrangeGroupViewBy = "Name";
      };
      # Free Ctrl+Space / Ctrl+Opt+Space (input-source switching) for the
      # editor/terminal. Replaces the whole hotkeys dict, so any other
      # custom system shortcut has to be listed here too.
      "com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
        "60" = {
          enabled = false;
          value = {
            parameters = [
              32
              49
              262144
            ];
            type = "standard";
          };
        };
        "61" = {
          enabled = false;
          value = {
            parameters = [
              32
              49
              786432
            ];
            type = "standard";
          };
        };
      };
    };

    trackpad = {
      Clicking = true; # tap to click is a w
      TrackpadThreeFingerDrag = true;
      TrackpadThreeFingerTapGesture = 2;
      TrackpadRightClick = true;
    };

    screencapture = {
      location = "~/Pictures";
      type = "png";
    };
  };

  # Caps Lock -> Escape on every keyboard.
  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToEscape = true;
  };
  # Built-in keyboard only: also swap Globe/Fn and Control. Not
  # swapLeftCtrlAndFn: it misses the Apple Silicon Globe key (0xFF0100000003)
  # and would turn an external keyboard's Ctrl into Fn. Runs after the
  # all-keyboards mapping above, and again at boot (activate-system).
  system.activationScripts.keyboard.text = lib.mkAfter ''
    hidutil property --matching '{"Built-In":true}' --set '{"UserKeyMapping":[
      {"HIDKeyboardModifierMappingSrc":30064771129,"HIDKeyboardModifierMappingDst":30064771113},
      {"HIDKeyboardModifierMappingSrc":280379760050179,"HIDKeyboardModifierMappingDst":30064771296},
      {"HIDKeyboardModifierMappingSrc":1095216660483,"HIDKeyboardModifierMappingDst":30064771300},
      {"HIDKeyboardModifierMappingSrc":30064771296,"HIDKeyboardModifierMappingDst":1095216660483},
      {"HIDKeyboardModifierMappingSrc":30064771300,"HIDKeyboardModifierMappingDst":1095216660483}
    ]}' > /dev/null
  '';

  # Display sleep differs on battery vs. power; power.sleep.display only
  # takes one value for both.
  system.activationScripts.postActivation.text = ''
    pmset -b displaysleep 30
    pmset -c displaysleep 120
  '';

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "robertmccrary"
    ];
  };

  nix.distributedBuilds = true;
  nix.buildMachines = [
    {
      hostName = "87.99.136.215";
      system = "x86_64-linux";
      sshUser = "root";
      sshKey = "/etc/nix/builder_key";
      maxJobs = 4;
      supportedFeatures = [
        "nixos-test"
        "benchmark"
        "big-parallel"
        "kvm"
      ];
    }
  ];

  system.stateVersion = 5;
}
