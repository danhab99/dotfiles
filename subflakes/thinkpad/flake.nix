{
  description = "thinkpad";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "thinkpad";

    options =
      { lib }:
      {
        enableLoudFan = lib.mkEnableOption "loud fan";

        # Tune live first (resets on logout), then copy values here:
        #   xinput set-prop "TPPS/2 Synaptics TrackPoint" "libinput Accel Profile Enabled" 0 1 0   # flat
        #   xinput set-prop "TPPS/2 Synaptics TrackPoint" "libinput Accel Speed" 0.3
        #   echo 160 | sudo tee /sys/devices/platform/i8042/serio1/sensitivity
        trackpoint = {
          accelProfile = lib.mkOption {
            type = lib.types.enum [ "flat" "adaptive" ];
            default = "flat";
            description = ''
              libinput accel profile for the TrackPoint only. The adaptive default
              amplifies the stick's pressure noise into jumps; flat maps pressure
              linearly to speed, which is steadier for small precise moves.
            '';
          };
          accelSpeed = lib.mkOption {
            type = lib.types.str;
            default = "0.0";
            description = "libinput Accel Speed for the TrackPoint, -1.0 .. 1.0.";
          };
          sensitivity = lib.mkOption {
            type = lib.types.nullOr (lib.types.ints.between 1 255);
            default = null;
            description = ''
              psmouse trackpoint sensitivity (kernel default 128). null leaves it alone.
              Synaptics TrackPoints only expose sensitivity/press_to_select, so the
              stock hardware.trackpoint module (IBM attrs, IBM name match) is a no-op here.
            '';
          };
        };
      };

    output =
      { pkgs
      , lib
      , cfg
      , ...
      }:
      let
        fanConfig = {
          startTemp = 45;
          fullSpeedTemp = 90;
          tempStep = 5;
          hysteresis = 5;
          minFanLevel = 2;
          maxFanLevel = 7;
          enableDisengaged = cfg.enableLoudFan;
        };

        generateFanLevels = config:
          let
            inherit (config) startTemp fullSpeedTemp tempStep hysteresis minFanLevel maxFanLevel enableDisengaged;

            numLevels = maxFanLevel - minFanLevel + 1;

            makeLevelEntry = idx:
              let
                fanLevel = minFanLevel + idx;
                upperTemp = startTemp + (idx * tempStep);
                lowerTemp = upperTemp - hysteresis;
              in
              [ fanLevel lowerTemp upperTemp ];

            intermediateLevels = lib.genList makeLevelEntry numLevels;

            offLevel = [ 0 0 startTemp ];
            disengagedLevel = [ 127 fullSpeedTemp 32767 ];

            finalLevel = if enableDisengaged then disengagedLevel else [ maxFanLevel (startTemp + ((numLevels - 1) * tempStep) - hysteresis) 32767 ];
          in
          [ offLevel ] ++ intermediateLevels ++ [ finalLevel ];

        fanLevels = generateFanLevels fanConfig;

        micMuteLed = "/sys/class/leds/platform::micmute/brightness";

        syncMicMuteLed = pkgs.writeShellScript "thinkpad-sync-mic-mute-led" ''
          set -euo pipefail

          led="${micMuteLed}"
          [ -e "$led" ] || exit 0

          source=$(${pkgs.pulseaudio}/bin/pactl get-default-source 2>/dev/null || true)
          [ -n "$source" ] || exit 0

          muted=$(${pkgs.pulseaudio}/bin/pactl get-source-mute "$source" | awk '{print $2}')
          if [ "$muted" = "yes" ]; then
            echo 1 > "$led"
          else
            echo 0 > "$led"
          fi
        '';

        micMuteToggle = pkgs.writeShellScriptBin "thinkpad-mic-mute-toggle" ''
          set -euo pipefail

          ${pkgs.pulseaudio}/bin/pactl set-source-mute @DEFAULT_SOURCE@ toggle
          ${syncMicMuteLed}
        '';

        micMuteLedWatcher = pkgs.writeShellScriptBin "thinkpad-mic-mute-led-watcher" ''
          set -euo pipefail

          led="${micMuteLed}"
          [ -e "$led" ] || exit 0

          sync_led() {
            source=$(${pkgs.pulseaudio}/bin/pactl get-default-source 2>/dev/null || true)
            [ -n "$source" ] || return 0

            muted=$(${pkgs.pulseaudio}/bin/pactl get-source-mute "$source" | awk '{print $2}')
            if [ "$muted" = "yes" ]; then
              echo 1 > "$led"
            else
              echo 0 > "$led"
            fi
          }

          sync_led

          ${pkgs.pulseaudio}/bin/pactl subscribe | while read -r event; do
            case "$event" in
              *" Event 'change' on source"*|*" Event 'new' on source"*|*" Event 'remove' on source"*)
                sync_led
                ;;
            esac
          done
        '';
      in
      {
        packages = with pkgs; [
          thinkfan
          lm_sensors
          brightnessctl
          micMuteToggle
          micMuteLedWatcher
        ];

        homeManager = {
          programs.zsh.shellAliases = {
            fan-max = "fan disengaged";
          };

          xsession.windowManager.i3.config.keybindings = {
            "XF86MonBrightnessUp" = "exec brightnessctl set +10%";
            "XF86MonBrightnessDown" = "exec brightnessctl set 10%-";
          };

          systemd.user.services.thinkpad-mic-mute-led-watcher = {
            Unit = {
              Description = "Sync ThinkPad F4 mic mute LED with PipeWire";
              After = [ "pipewire.service" "wireplumber.service" ];
            };
            Service = {
              Type = "simple";
              Restart = "on-failure";
              ExecStart = "${micMuteLedWatcher}/bin/thinkpad-mic-mute-led-watcher";
            };
            Install = {
              WantedBy = [ "graphical-session.target" ];
            };
          };

          home.file = {
            ".config/xfce4/xfconf/xfce-perchannel-xml/xfce4-power-manager.xml" = {
              text = ''
                <?xml version="1.1" encoding="UTF-8"?>

                <channel name="xfce4-power-manager" version="1.0">
                  <property name="xfce4-power-manager" type="empty">
                    <property name="brightness-switch-restore-on-exit" type="int" value="1"/>
                    <property name="brightness-switch" type="int" value="0"/>
                    <property name="show-tray-icon" type="bool" value="true"/>
                    <property name="critical-power-level" type="uint" value="4"/>
                    <property name="dpms-on-ac-sleep" type="uint" value="0"/>
                    <property name="dpms-on-ac-off" type="uint" value="0"/>
                    <property name="dpms-enabled" type="bool" value="false"/>
                    <property name="critical-power-action" type="uint" value="4"/>
                  </property>
                </channel>
              '';
            };
          };
        };

        nixos = {
          services.acpid.enable = true;
          services.acpid.lidEventCommands= "systemctl suspend";

          # Boot-time USB power lock only. Periodic re-enforce lives in
          # kvm-switch (10min + flock) when that module is enabled — a 1min
          # timer here doubled writes into power/* and amplified hub storms.
          systemd.services.usb-power-management-disable = {
            description = "Disable USB power management for all devices to prevent dock disconnects";
            wantedBy = [ "multi-user.target" ];
            after = [ "systemd-udev-settle.service" ];
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStart = "${pkgs.bash}/bin/bash /etc/nixos/scripts/disable-usb-suspend.sh";
              ExecStartPost = "${pkgs.coreutils}/bin/sleep 2";
            };
          };

          services.xserver.videoDrivers = [
            "modesetting"
          ];

          services.udev.extraRules = ''
            SUBSYSTEM=="leds", KERNEL=="platform::micmute", MODE="0664", GROUP="input"
          '' + lib.optionalString (cfg.trackpoint.sensitivity != null) ''
            ACTION=="add|change", SUBSYSTEM=="input", ATTR{name}=="*TrackPoint*", ATTR{device/sensitivity}="${toString cfg.trackpoint.sensitivity}"
          '';

          # Per-device so external mice and the touchpad keep their own settings.
          # mkAfter: must follow the libinput catch-all InputClass to override it.
          services.xserver.inputClassSections = lib.mkAfter [
            ''
              Identifier "thinkpad trackpoint"
              MatchIsPointer "on"
              MatchProduct "TrackPoint"
              MatchDriver "libinput"
              Option "AccelProfile" "${cfg.trackpoint.accelProfile}"
              Option "AccelSpeed" "${cfg.trackpoint.accelSpeed}"
            ''
          ];

          services.udev.packages =
            let
              hwdbText = ''
                evdev:name:ThinkPad Extra Buttons:dmi:bvn*:bvr*:bd*:svnLENOVO*:pn*:*
                 KEYBOARD_KEY_4b=playpause
                 KEYBOARD_KEY_4c=nextsong
                 KEYBOARD_KEY_4d=previoussong
              '';
            in
            [
              (pkgs.runCommand "thinkpad-hwdb" { } ''
                mkdir -p $out/lib/udev/hwdb.d
                echo "${hwdbText}" > $out/lib/udev/hwdb.d/99-thinkpad-xf86.hwdb
              '')
            ];

          powerManagement = {
            enable = true;
            cpuFreqGovernor = "performance";
          };

          services.tlp = {
            enable = true;
            settings = {
              CPU_BOOST_ON_AC = 1;
              CPU_SCALING_GOVERNOR_ON_AC = "performance";
              CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
              CPU_BOOST_ON_BAT = 1;
              CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
              CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";

              USB_AUTOSUSPEND = 0;
              USB_DENYLIST = "0bda:0411 0bda:5411 05e3:0626 05e3:0610 1a40:0801";
              USB_AUTOSUSPEND_DISABLE_ON_SHUTDOWN = 1;
            };
          };
          services.hardware.bolt.enable = true;

          services.thinkfan = {
            enable = true;

            sensors = [
              {
                type = "hwmon";
                query = "/sys/class/hwmon/hwmon*/temp*_input";
              }
            ];

            fans = [
              {
                type = "tpacpi";
                query = "/proc/acpi/ibm/fan";
              }
            ];

            levels = [
              [
                0
                0
                55
              ]
              [
                1
                50
                60
              ]
              [
                2
                55
                65
              ]
              [
                3
                60
                70
              ]
              [
                4
                65
                75
              ]
              [
                5
                70
                80
              ]
              [
                6
                75
                85
              ]
              [
                7
                80
                90
              ]
              [
                127
                85
                32767
              ]
            ];
          };

          boot.extraModprobeConfig = ''
            options thinkpad_acpi fan_control=1
          '';

          module.zsh.extras = ''
            fan() {
              echo "level $1" | sudo tee /proc/acpi/ibm/fan
            }
          '';
        };
      };
  };
}
