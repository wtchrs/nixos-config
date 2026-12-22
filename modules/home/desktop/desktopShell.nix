{
  config,
  flake,
  lib,
  pkgs,
  ...
}:

let
  # The HM module comes from the dms input, but the package comes from nixpkgs.
  dmsInputVersion = flake.inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.dms-shell.version;
  dmsInputMinor = lib.versions.majorMinor dmsInputVersion;
  nixpkgsMinor = lib.versions.majorMinor pkgs.dux-shell.version;

  lockScreenWidgets = [
    {
      id = "lock_clock";
      widgetType = "desktopClock";
      enabled = true;
      config = {
        displayPreferences = [ "all" ];
        syncPositionAcrossScreens = true;
        style = "expressive";
        transparency = 0;
        weight = 0;
        twoTone = false;
        showDate = true;
        showDigitalSeconds = false;
        showAnalogNumbers = false;
        showAnalogSeconds = true;
        autoPosition = false;
        colorMode = "default";
        customColor = "#ffffff";
      };
    }
    {
      id = "lock_auth";
      widgetType = "lockAuth";
      enabled = true;
      config = {
        displayPreferences = [ "all" ];
        syncPositionAcrossScreens = true;
        style = "expressive";
        profileVisibility = "always";
        passwordVisibility = "always";
      };
    }
    {
      id = "lock_notifications";
      widgetType = "lockNotifications";
      enabled = true;
      config = {
        displayPreferences = [ "all" ];
        syncPositionAcrossScreens = true;
        mode = 2;
      };
    }
    {
      id = "lock_status";
      widgetType = "lockStatus";
      enabled = true;
      config = {
        displayPreferences = [ "all" ];
        syncPositionAcrossScreens = true;
        showMediaPlayer = true;
        showWeather = true;
        background = false;
      };
    }
    {
      id = "lock_power";
      widgetType = "lockPower";
      enabled = false;
      config = {
        displayPreferences = [ "all" ];
        syncPositionAcrossScreens = true;
        shape = "round";
      };
    }
  ];
in
{
  imports = [
    flake.inputs.dms.homeModules.dank-material-shell
  ];

  assertions = [
    {
      # Patch versions may differ: the stable branch often runs ahead of nixpkgs.
      assertion = dmsInputMinor == nixpkgsMinor;
      message = "The dms input is ${dmsInputVersion}, but nixpkgs dux-shell is ${pkgs.dux-shell.version}. Point the dms input at stable-${nixpkgsMinor} and review the DMS settings.";
    }
  ];

  # Calculation engines for the Calculator launcher plugin.
  home.packages = [
    pkgs.libqalculate
    pkgs.numbat
  ];

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;

    # Use the nixpkgs build: it matches the nixpkgs dux-greeter version.
    # Umbriel 1.1 reads a bare workspace-switch argument as a workspace name and
    # requires --index with --output, so the workspace switcher passes --index.
    # The patch rebuilds DMS locally because the binary cache lacks this build.
    package = pkgs.dux-shell.overrideAttrs (old: {
      # The upstream preBuild embeds ../quickshell with make sync-shell, so patch it first.
      preBuild = ''
        chmod -R u+w ../quickshell
        substituteInPlace ../quickshell/Services/CompositorService.qml \
          --replace-fail \
            'UmbrielService.action("workspace-switch", String(record.idx),' \
            'UmbrielService.action("workspace-switch", "--index", String(record.idx),'
      ''
      + old.preBuild;
    });

    # Plugin settings make plugin_settings.json a read-only store link, so the settings GUI cannot save changes.
    # The attribute name is the settings key, so it must match the manifest id.
    plugins.calculator = {
      # The upstream tags stop at 0.3.3; this main commit is plugin version 0.3.6.
      src = pkgs.fetchFromGitHub {
        owner = "rochacbruno";
        repo = "DankCalculator";
        rev = "de63b2a40b823d6c08fb17dcf772251cf697e1e6";
        hash = "sha256-F03y+758ISswbJ4SquIza4yD4dvgSVQTe/YFeB0MWIg=";
      };
      settings = {
        trigger = "=";
        noTrigger = false;
        calcEngine = "qalc";
        keepLastResults = "10";
        persistHistoryOnFile = true;
        # The default history file is in the plugin directory, which is a read-only store path.
        historyFilePath = "${config.xdg.stateHome}/dms/calculator_history.json";
      };
    };

    settings = {
      # Prevent legacy migrations from changing defaults in this sparse config.
      configVersion = 42;

      clockFormat = "24h";
      radiusStrength = 38;
      windSpeedUnit = "ms";

      controlCenterWidgets = [
        {
          id = "user";
          enabled = true;
          w = 4;
          h = 1;
          col = 0;
          row = 0;
        }
        {
          id = "settings";
          enabled = true;
          w = 1;
          h = 1;
          small = true;
          col = 5;
          row = 0;
        }
        {
          id = "lock";
          enabled = true;
          w = 1;
          h = 1;
          small = true;
          col = 6;
          row = 0;
        }
        {
          id = "power";
          enabled = true;
          w = 1;
          h = 1;
          small = true;
          col = 7;
          row = 0;
        }
        {
          id = "volumeSlider";
          enabled = true;
          w = 4;
          h = 1;
          col = 0;
          row = 1;
        }
        {
          id = "brightnessSlider";
          enabled = true;
          w = 4;
          h = 1;
          col = 4;
          row = 1;
        }
        {
          id = "wifi";
          enabled = true;
          w = 4;
          h = 1;
          col = 0;
          row = 2;
        }
        {
          id = "bluetooth";
          enabled = true;
          w = 4;
          h = 1;
          col = 4;
          row = 2;
        }
        {
          id = "audioOutput";
          enabled = true;
          w = 4;
          h = 1;
          col = 0;
          row = 3;
        }
        {
          id = "audioInput";
          enabled = true;
          w = 4;
          h = 1;
          col = 4;
          row = 3;
        }
        {
          id = "nightMode";
          enabled = true;
          w = 2;
          h = 1;
          col = 0;
          row = 4;
          small = true;
        }
        {
          id = "darkMode";
          enabled = true;
          w = 2;
          h = 1;
          col = 2;
          row = 4;
          small = true;
        }
        {
          id = "doNotDisturb";
          enabled = true;
          w = 2;
          h = 1;
          col = 4;
          row = 4;
          small = true;
        }
        {
          id = "idleInhibitor";
          enabled = true;
          w = 2;
          h = 1;
          col = 6;
          row = 4;
          small = true;
        }
        {
          id = "edit";
          enabled = true;
          w = 1;
          h = 1;
          small = true;
          col = 4;
          row = 0;
        }
        {
          id = "runningApps";
          enabled = true;
          w = 4;
          h = 1;
          small = true;
          col = 0;
          row = 5;
        }
        {
          id = "builtin_tailscale";
          enabled = true;
          w = 4;
          h = 1;
          col = 4;
          row = 5;
          small = true;
        }
      ];

      dashCards = [
        {
          id = "clock";
          w = 2;
          h = 1;
          col = 0;
          row = 0;
        }
        {
          id = "weather";
          w = 1;
          h = 1;
          col = 2;
          row = 0;
        }
        {
          id = "notifications";
          w = 3;
          h = 4;
          col = 0;
          row = 1;
        }
        {
          id = "calendar";
          w = 3;
          h = 3;
          col = 3;
          row = 0;
        }
        {
          id = "media";
          w = 3;
          h = 2;
          col = 3;
          row = 3;
        }
      ];

      dashOptions.overview.panelRows = 4;
      dashOptions.media.cardBackgrounds = true;
      audioWheelScrollAmount = 1;
      appIdSubstitutions = [ ];
      launcherStyle = "island";
      syncModeWithPortal = false;

      # Delegate lock-screen and greeter authentication to the system's PAM policy.
      lockPamExternallyManaged = true;
      greeterPamExternallyManaged = true;

      lockBeforeSuspend = true;

      lockScreenWidgetInstances = lockScreenWidgets;
      greeterWidgetInstances =
        builtins.map (
          widget: if widget.widgetType == "lockPower" then widget // { enabled = true; } else widget
        ) (builtins.filter (widget: widget.widgetType != "lockNotifications") lockScreenWidgets)
        ++ [
          {
            id = "greeter_session";
            widgetType = "greeterSession";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
            };
          }
        ];

      # Idle timeouts are measured in seconds.
      batteryLockTimeout = 5 * 60;
      batteryMonitorTimeout = 10 * 60;
      batterySuspendTimeout = 15 * 60;
      acLockTimeout = 20 * 60;
      acMonitorTimeout = 30 * 60;

      dockConfigs = [
        {
          id = "dock";
          name = "Dock";
          openOnOverview = true;
          iconSize = 40;
          itemSpacing = 4;
          bottomGap = -8;
          followInterfaceStyle = false;
          transparency = 0.65;
          editOnRightClick = true;
          launcherLogoMode = "apps";
          showTrash = true;
          trashFileManager = "nautilus";
          order = [
            "dock_launcher"
            "dock_1793174442427"
            "dock_1793174994061"
            "dock_1793174461681"
            "dock_apps"
            "dock_1793174592402"
            "dock_trash"
          ];
          widgets = [
            {
              id = "dock_launcher";
              widgetId = "dockLauncher";
            }
            {
              id = "dock_apps";
              widgetId = "appsDock";
              enabled = false;
            }
            {
              id = "dock_trash";
              widgetId = "dockTrash";
            }
            {
              id = "dock_1793174442427";
              widgetId = "clock";
              clockNotificationBadge = true;
            }
            {
              id = "dock_1793174461681";
              widgetId = "music";
            }
            {
              id = "dock_1793174592402";
              widgetId = "colorPicker";
            }
            {
              id = "dock_1793174994061";
              widgetId = "weather";
            }
          ];
        }
      ];

      notificationCompactMode = true;
      osdAlwaysShowValue = true;
      osdInputMethodEnabled = false;
      osdMediaPlaybackEnabled = false;
      osdPowerProfileEnabled = true;

      # Bar arrays replace the default configuration rather than merging with it.
      barConfigs =
        let
          workspaceSwitcher = {
            id = "workspaceSwitcher";
            workspaceFocusedBorderEnabled = true;
            workspaceIndicatorStyle = "dots";
            workspaceIndicatorCompact = true;
          };
          mainBar = {
            id = "default";
            name = "Main Bar";
            enabled = true;
            position = 0;
            screenPreferences = [ "all" ];
            showOnLastDisplay = true;
            openOnOverview = true;
            leftWidgets = [
              "launcherButton"
              workspaceSwitcher
              "runningApps"
              "focusedWindow"
            ];
            centerWidgets = [
              "music"
              "clock"
              "weather"
            ];
            rightWidgets = [
              "systemTray"
              "clipboard"
              "notificationButton"
              "cpuUsage"
              "memUsage"
              "battery"
              {
                id = "controlCenterButton";
                showMicPercent = true;
              }
            ];
            noBackground = true;

            island = true;
            islandInteractionMode = "click";
            islandMediaAutoSwitch = true;
            islandCompactThickness = 36;
            gothCornerRadiusOverride = true;
            islandSatelliteFollowInterfaceStyle = false;
            islandSatelliteTransparency = 0.65;
            islandSatelliteGap = 32;
            islandHomeLayout = [
              {
                id = "media";
                enabled = true;
              }
              {
                id = "clock";
                enabled = true;
              }
              {
                id = "notifications";
                enabled = true;
              }
              {
                id = "privacy";
                enabled = true;
              }
              {
                id = "workspaces";
                enabled = false;
              }
              {
                id = "tray";
                enabled = false;
              }
              {
                id = "weather";
                enabled = false;
              }
              {
                id = "status";
                enabled = false;
              }
              {
                id = "volume";
                enabled = false;
              }
              {
                id = "brightness";
                enabled = false;
              }
            ];
          };
        in
        [
          mainBar
          (
            mainBar
            // {
              id = "dot1793004804558";
              name = "Dot";
              enabled = false;
              island = false;
              dot = true;
              followInterfaceStyle = false;
              leftWidgets = [
                "launcherButton"
                workspaceSwitcher
                "focusedWindow"
                "runningApps"
              ];
            }
          )
        ];
    };
  };
}
