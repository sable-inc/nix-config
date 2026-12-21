{
  self,
  config,
  lib,
  pkgs,
  user,
  ...
}:
let
  sharedSystemPackages = import ../shared/system-packages.nix { inherit pkgs; };
  # The hidden IT admin Iru creates. With sable.homebrewAdmin it owns and runs Homebrew, so `user`
  # (still primaryUser, for the dock, Finder and system defaults) can be a standard account.
  brewAdmin = "sableadmin";
  brewUser = if config.sable.homebrewAdmin then brewAdmin else user;
  brewPrefix = config.homebrew.prefix;
in
{
  imports = [
    ../shared
    ./home-manager.nix
    ./profile.nix
    ./orca.nix
    ./agents.nix
    {
      options.sable.homebrewAdmin = lib.mkEnableOption ''
        Homebrew owned by the hidden admin ${brewAdmin} instead of ${user}, so ${user} can be demoted to a
        standard user. Iru must create ${brewAdmin} first. Opt in per Mac in local.nix (docs/new-mac-runbook.md, Part J)
      '';
    }
  ];
  environment = {
    shells = [
      pkgs.zsh
    ];
    systemPackages = sharedSystemPackages ++ [
      pkgs.appcleaner
    ];
    # sable-doctor checks the Homebrew admin when this is in the running system.
    etc."sable-homebrew-admin" = lib.mkIf config.sable.homebrewAdmin { text = "${brewAdmin}\n"; };
  };
  homebrew = {
    enable = true;
    # nix-darwin runs `sudo --user=<homebrew.user> brew bundle`; it defaults to primaryUser, so set it with nix-homebrew.user.
    user = brewUser;
    brews = [
      "livekit-cli"
    ];
    casks = [
      "chatgpt" # Codex desktop is now part of the ChatGPT app.
      "claude"
      # Cursor is now the cask "grok-build-app" (installs Grok Build.app; Homebrew renamed it from "cursor" on Dec 1, 2026).
      # Not nix: a store copy is read-only, so it could not update itself.
      "grok-build-app"
      "google-chrome"
      "ghostty"
      "orbstack"
      "wispr-flow"
      "zoom"
    ]
    # Devin Desktop (auto-updating, bundles the CLI) is for new hires only.
    ++ lib.optional (config.sable.profile == "onboard") "devin-desktop";
    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      extraEnv.HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS = "1";
      upgrade = true;
    };
  };
  networking = {
    knownNetworkServices = [
      "Wi-Fi"
    ];
    dns = [
      "1.1.1.1"
      "1.0.0.1"
      "2606:4700:4700::1111"
      "2606:4700:4700::1001"
    ];
    hostName = lib.mkDefault "darwin";
  };
  nix = {
    gc.interval = {
      Hour = 2;
      Minute = 30;
    };
  };
  nix-homebrew = {
    user = brewUser;
    enable = true;
    autoMigrate = true;
  };
  power.sleep = {
    computer = 20;
    display = 15;
  };
  programs = {
    zsh.enable = true;
  };
  security.pam.services.sudo_local = {
    reattach = true;
    touchIdAuth = true;
  };
  system = {
    # >>> homebrew-admin (scripts/check-baseline.sh reads this block)
    # Checks run before activation changes anything. nix-homebrew's setup runs `id -u` and `dscl` on the
    # user much later and dies part way through, so a missing admin stops here, with the fix.
    checks.text = lib.mkIf config.sable.homebrewAdmin ''
      brewAdminError=""
      if ! brewAdminUid=$(/usr/bin/id -u ${brewAdmin} 2>/dev/null); then
        brewAdminError="the user ${brewAdmin} does not exist"
      elif [ "$brewAdminUid" -ge 500 ]; then
        brewAdminError="${brewAdmin} has UID $brewAdminUid, not below 500, so it is not hidden"
      elif ! /usr/sbin/dseditgroup -o checkmember -m ${brewAdmin} admin >/dev/null 2>&1; then
        brewAdminError="${brewAdmin} is not in the admin group"
      elif ! brewAdminHome=$(/usr/bin/dscl . -read /Users/${brewAdmin} NFSHomeDirectory 2>/dev/null) ||
        [ ! -d "''${brewAdminHome#NFSHomeDirectory: }" ]; then
        brewAdminError="${brewAdmin} has no home directory (brew bundle runs with it as HOME)"
      fi
      if [ -n "$brewAdminError" ]; then
        printf >&2 '\e[1;31merror: sable.homebrewAdmin is on, but %s; aborting activation\e[0m\n' "$brewAdminError"
        printf >&2 'Nothing was changed. Either:\n'
        printf >&2 '  - create the hidden admin ${brewAdmin} in Iru (UID below 500, in admin, with a home directory) and rerun build-switch, or\n'
        printf >&2 '  - remove sable.homebrewAdmin from /etc/nix-darwin/local.nix and rerun build-switch (as an admin).\n'
        printf >&2 'See docs/new-mac-runbook.md, Part J.\n'
        exit 2
      fi
    '';
    # nix-homebrew chowns only what it creates: autoMigrate acts on a non-nix Homebrew, and an already
    # nix-managed prefix keeps its owner. Hand over everything ${brewAdmin} doesn't own yet before `brew bundle`
    # runs as it. -h: never follow a link (Library/Homebrew points into the nix store).
    activationScripts.extraActivation.text = lib.mkIf config.sable.homebrewAdmin ''
      if [ -d ${brewPrefix} ]; then
        # A bare assignment, so a failed scan stops activation instead of reading as "nothing to hand over".
        brewNotOwned=$(/usr/bin/find ${brewPrefix} ! -user ${brewAdmin} -print -quit)
        if [ -n "$brewNotOwned" ]; then
          echo >&2 "handing ${brewPrefix} to ${brewAdmin}..."
          /usr/bin/find ${brewPrefix} ! -user ${brewAdmin} -exec /usr/sbin/chown -h ${brewAdmin} {} +
        fi
      fi
    '';
    # <<< homebrew-admin
    configurationRevision = self.rev or self.dirtyRev or null;
    defaults = {
      dock = {
        persistent-apps = [
          "/Applications/Google Chrome.app"
          "/System/Applications/Mail.app"
          "/System/Applications/Calendar.app"
          "/Applications/Nix Apps/Spotify.app"
          "/System/Applications/Utilities/Terminal.app/"
          "/Applications/Ghostty.app"
          "/Applications/Grok Build.app"
          "${config.users.users.${user}.home}/Applications/Home Manager Apps/Visual Studio Code.app"
          "/Applications/Nix Apps/Slack.app"
          "/System/Applications/System Settings.app"
        ];
        launchanim = false;
        mru-spaces = false;
        show-recents = false;
        wvous-br-corner = 1;
      };
      finder = {
        _FXSortFoldersFirst = true;
        AppleShowAllExtensions = true;
        AppleShowAllFiles = false;
        CreateDesktop = false;
        FXEnableExtensionChangeWarning = false;
        FXPreferredViewStyle = "clmv";
        FXRemoveOldTrashItems = true;
        NewWindowTarget = "Home";
      };
      hitoolbox.AppleFnUsageType = "Change Input Source";
      loginwindow.GuestEnabled = false;
      menuExtraClock = {
        Show24Hour = true;
        ShowAMPM = false;
        ShowDate = 1;
      };
      NSGlobalDomain = {
        AppleEnableMouseSwipeNavigateWithScrolls = false;
        AppleEnableSwipeNavigateWithScrolls = false;
        AppleICUForce24HourTime = true;
        AppleMeasurementUnits = "Centimeters";
        AppleScrollerPagingBehavior = true;
        AppleShowAllExtensions = true;
        AppleShowAllFiles = false;
        AppleSpacesSwitchOnActivate = false;
        AppleTemperatureUnit = "Celsius";
      };
      WindowManager = {
        EnableStandardClickToShowDesktop = false;
        EnableTiledWindowMargins = false;
        EnableTilingByEdgeDrag = false;
        EnableTilingOptionAccelerator = false;
        EnableTopTilingByEdgeDrag = false;
        StandardHideDesktopIcons = true;
        StandardHideWidgets = true;
      };
    };
    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToEscape = true;
    };
    primaryUser = user;
    stateVersion = 6;
  };
  users.users.${user} = {
    home = "/Users/${user}";
    isHidden = false;
  };
}
