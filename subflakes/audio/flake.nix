{
  description = "audio";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "audio";

    options =
      { lib }:
        with lib;
        {
          enableBluetooth = lib.mkEnableOption "enableBluetooth";
          # Preferred mic when no Bluetooth headset is connected.
          # WirePlumber node.name match (supports ~ glob).
          preferredSourceMatch = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "~alsa_input.usb-046d_C270.*";
            description = ''
              Raise this microphone above built-in / dock mics. Bluetooth
              headset input still wins when connected. When echo cancel is
              enabled, the cancelled virtual source ranks above this.
            '';
          };
          # Mics that must never be offered to applications, full stop (e.g. a
          # built-in laptop mic you never want picked over the desk mic).
          # WirePlumber node.name matches (supports ~ glob). Unlike
          # preferredSourceMatch this fully disables the node: it will not
          # exist, so it cannot be an echo-cancel capture target either.
          disabledSourceMatches = mkOption {
            type = types.listOf types.str;
            default = [ ];
            example = [ "~alsa_input.pci-.*" ];
            description = ''
              Microphones hidden from every app's device picker. Use for
              hardware you never intend to record from.
            '';
          };
          enableEchoCancel = mkEnableOption "PipeWire WebRTC acoustic echo cancellation";
          # Exact hardware mic node.name that AEC listens to (not a glob).
          echoCancelCaptureTarget = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "alsa_input.usb-046d_C270_HD_WEBCAM_B238AF60-02.mono-fallback";
            description = ''
              Hardware source the echo-cancel capture stream should use.
              Pin this so AEC does not try to listen to its own virtual source.
            '';
          };
          # Exactly one speaker and one mic, both decided here, always behind
          # WebRTC echo cancellation. Apps see a single sink and a single
          # source (the echo-cancelled pair); every other ALSA card, every
          # Bluetooth audio device, and every "Monitor of ..." source is
          # hidden or never created. WirePlumber does not remember runtime
          # device choices, so nothing set in an app or pavucontrol survives a
          # restart. Mutually exclusive with the preference/echo options above.
          locked = {
            enable = mkEnableOption "fixed single speaker + single mic, always echo-cancelled";
            card = mkOption {
              type = types.str;
              example = "alsa_card.pci-0000_00_1f.3";
              description = "ALSA device.name of the only sound card left enabled.";
            };
            sink = mkOption {
              type = types.str;
              example = "alsa_output.pci-0000_00_1f.3.analog-stereo";
              description = "ALSA node.name of the speaker. Hidden from apps; fed by the echo-cancel sink.";
            };
            source = mkOption {
              type = types.str;
              example = "alsa_input.pci-0000_00_1f.3.analog-stereo";
              description = "ALSA node.name of the mic. Hidden from apps; read by the echo canceller.";
            };
            sourceVolume = mkOption {
              type = types.float;
              default = 0.064;
              description = ''
                Hardware mic route volume set at every start. Linear: the cube
                of the value wpctl/pavucontrol show (WirePlumber's own sink
                default 0.064 is 0.4 in wpctl). Keep the codec's boost stage
                off and the raw mic unclipped at full speaker volume, or the
                echo becomes non-linear and AEC can't remove it.
              '';
            };
          };
          # enableJACK = lib.mkEnableOption "enableJACK";
        };

    output =
      { pkgs
      , cfg
      , lib
      , ...
      }:
      let
        # Priority ladder (higher wins):
        #   1. Bluetooth headset sink/source (when connected)
        #   2. Echo-cancelled virtual mic (when enableEchoCancel)
        #   3. preferredSourceMatch (e.g. raw C270)
        #   4. everything else demoted below that
        #
        # Sink priorities stay ≤1500 so sink monitors cannot beat real mics.
        # When AEC is on, raw preferred mic stays available for capture but
        # ranks below echo_cancel.source (2300) so apps pick the cancelled mic.
        preferredSourcePriority = if cfg.enableEchoCancel then 2100 else 2200;

        preferredSourceConfig = lib.optionalAttrs (cfg.preferredSourceMatch != null) {
          "52-preferred-source" = {
            "monitor.alsa.rules" = [
              {
                matches = [
                  { "node.name" = cfg.preferredSourceMatch; }
                ];
                actions = {
                  update-props = {
                    "priority.session" = preferredSourcePriority;
                    "priority.driver" = preferredSourcePriority;
                  };
                };
              }
              {
                matches = [
                  { "node.name" = "~alsa_input.pci-.*"; }
                ];
                actions = {
                  update-props = {
                    "priority.session" = 1500;
                    "priority.driver" = 1500;
                  };
                };
              }
              {
                matches = [
                  { "node.name" = "~alsa_input.usb-Lenovo_.*"; }
                ];
                actions = {
                  update-props = {
                    "priority.session" = 1800;
                    "priority.driver" = 1800;
                  };
                };
              }
            ];
          };
        };

        disabledSourceConfig = lib.optionalAttrs (cfg.disabledSourceMatches != [ ]) {
          "54-disabled-sources" = {
            "monitor.alsa.rules" = map
              (match: {
                matches = [{ "node.name" = match; }];
                actions.update-props."node.disabled" = true;
              })
              cfg.disabledSourceMatches;
          };
        };

        bluetoothPriorityConfig = lib.optionalAttrs (cfg.enableBluetooth && !lk.enable) {
          "53-prefer-bluetooth" = {
            "monitor.bluez.rules" = [
              {
                matches = [
                  { "node.name" = "~bluez_output.*"; }
                ];
                actions = {
                  update-props = {
                    "priority.session" = 1400;
                    "priority.driver" = 1400;
                  };
                };
              }
              {
                matches = [
                  { "node.name" = "~bluez_input.*"; }
                ];
                actions = {
                  update-props = {
                    "priority.session" = 2500;
                    "priority.driver" = 2500;
                  };
                };
              }
            ];
          };
        };

        # Hide the raw AEC input mic from every app while keeping it usable as
        # the echo canceller's capture target. Audio/Source/Internal is
        # WirePlumber's own class for capture nodes only PipeWire-internal
        # streams should consume (monitors/alsa.lua uses it for split-PCM HW
        # nodes): pipewire-pulse only lists Audio/Source, Audio/Source/Virtual
        # and Audio/Duplex, and default-nodes never picks /Internal as the
        # default source. WirePlumber still makes it a linkable output, so
        # echo_cancel.capture's explicit node.target keeps linking to it.
        # (node.disabled would remove the node and break AEC.)
        hiddenAecTargetConfig =
          lib.optionalAttrs (cfg.enableEchoCancel && cfg.echoCancelCaptureTarget != null) {
            "55-hide-aec-capture-target" = {
              "monitor.alsa.rules" = [
                {
                  matches = [
                    { "node.name" = cfg.echoCancelCaptureTarget; }
                  ];
                  actions.update-props = {
                    "media.class" = "Audio/Source/Internal";
                  };
                }
              ];
            };
          };

        lk = cfg.locked;

        # Locked mode, WirePlumber side. Within one rules array every matching
        # rule is applied in order, so the catch-alls come first and the
        # keepers re-enable themselves after.
        lockedWireplumberConfig = lib.optionalAttrs lk.enable {
          "50-locked-devices" = {
            "monitor.alsa.rules" = [
              # Every sound card off (docks, webcams, USB headsets, anything
              # plugged in later)...
              {
                matches = [{ "device.name" = "~alsa_card.*"; }];
                actions.update-props."device.disabled" = true;
              }
              # ...except the one we use.
              {
                matches = [{ "device.name" = lk.card; }];
                actions.update-props."device.disabled" = false;
              }
              # Every ALSA node on it off (HDMI/DP outputs, alt inputs)...
              {
                matches = [{ "node.name" = "~alsa_.*"; }];
                actions.update-props."node.disabled" = true;
              }
              # ...except the speaker and mic, which stay alive but are
              # reclassified /Internal: WirePlumber still links the echo
              # canceller to them, while pipewire-pulse (Firefox/Teams) never
              # lists them and default-nodes never picks them.
              {
                matches = [{ "node.name" = lk.sink; }];
                actions.update-props = {
                  "node.disabled" = false;
                  "media.class" = "Audio/Sink/Internal";
                };
              }
              {
                matches = [{ "node.name" = lk.source; }];
                actions.update-props = {
                  "node.disabled" = false;
                  "media.class" = "Audio/Source/Internal";
                };
              }
            ];

            # No Bluetooth audio nodes at all (headsets would be a 2nd
            # sink/source). The BlueZ daemon itself is left to enableBluetooth.
            # (Also BLE MIDI, previously a hand-made ~/.config override.)
            "wireplumber.profiles".main = {
              "hardware.bluetooth" = "disabled";
              "monitor.bluez-midi" = "disabled";
            };

            # Config, not runtime state, decides devices: don't restore
            # remembered profiles/ports/defaults/stream targets, and don't let
            # metadata (pavucontrol, pactl move-*) re-route streams.
            "wireplumber.settings" = {
              "device.restore-profile" = false;
              "device.restore-routes" = false;
              "node.restore-default-targets" = false;
              "node.stream.restore-target" = false;
              "linking.allow-moving-streams" = false;
              # Hardware speaker gain pinned at 100%; user volume is the
              # echo-cancel sink's (software, pre-AEC, so the reference
              # stays exact).
              "device.routes.default-sink-volume" = 1.0;
              # Mic hardware gain, applied fresh every start (routes aren't
              # restored). WirePlumber's own default here is 1.0, which ACP
              # maps to max capture + max boost.
              "device.routes.default-source-volume" = lk.sourceVolume;
            };
          };
        };

        # Locked mode, PipeWire side: sink mode (not monitor.mode). Apps play
        # into echo_cancel.sink, which is the AEC reference and plays out to
        # the fixed speaker; apps record from echo_cancel.source, cancelled
        # from the fixed mic. Speaker and mic share one codec clock, so AEC
        # has no cross-device drift to fight.
        lockedEchoCancelModule = lib.optionalAttrs lk.enable {
          "60-echo-cancel" = {
            # Pin the graph to exactly one WebRTC block (10 ms = 480 frames).
            # The module emits one 480-frame buffer per block
            # (module-echo-cancel.c process()), so any other quantum
            # leaves part of every cycle empty: at the default (its 480
            # request rounded down to power-of-two 256) the cancelled mic
            # had ~20 audible dropouts/s and the ALSA ends xrun'd ~75/s;
            # forced to 960 the gaps remained. At 480: zero gaps and no
            # xrun growth on any node.
            "context.properties" = {
              "clock.power-of-two-quantum" = false;
              "default.clock.quantum" = 480;
              "default.clock.min-quantum" = 480;
              "default.clock.max-quantum" = 480;
            };
            "context.modules" = [
              {
                name = "libpipewire-module-echo-cancel";
                args = {
                  "library.name" = "aec/libspa-aec-webrtc";
                  "aec.args" = {
                    "webrtc.gain_control" = false;
                    "webrtc.high_pass_filter" = true;
                    "webrtc.noise_suppression" = true;
                  };
                  # Both hardware ends: pinned, and if missing stay unlinked
                  # rather than fall back to some other device.
                  "capture.props" = {
                    "node.name" = "echo_cancel.capture";
                    "node.description" = "Echo Cancel Capture";
                    "target.object" = lk.source;
                    "node.dont-fallback" = true;
                    "node.linger" = true;
                  };
                  "playback.props" = {
                    "node.name" = "echo_cancel.playback";
                    "node.description" = "Echo Cancel Playback";
                    "target.object" = lk.sink;
                    "node.dont-fallback" = true;
                    "node.linger" = true;
                  };
                  "source.props" = {
                    "node.name" = "echo_cancel.source";
                    "node.description" = "Microphone (echo cancelled)";
                    "priority.session" = 2000;
                    "priority.driver" = 2000;
                  };
                  "sink.props" = {
                    "node.name" = "echo_cancel.sink";
                    "node.description" = "Speakers (echo cancelled)";
                    "priority.session" = 2000;
                    "priority.driver" = 2000;
                  };
                };
              }
            ];
          };
        };

        # pipewire-pulse lists a "Monitor of <sink>" source for every
        # Audio/Sink, with no config switch (manager.c
        # pw_manager_object_is_monitor), and Firefox shows those as mics
        # (bugzilla 1902436). Only the services use this package.
        lockedPipewire = pkgs.pipewire.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./pulse-hide-monitors.patch ];
        });

        # monitor.mode: tap the default sink's monitor (no virtual sink to
        # force apps through). Apps should record from echo_cancel.source.
        echoCancelModule = lib.optionalAttrs cfg.enableEchoCancel {
          "60-echo-cancel" = {
            "context.modules" = [
              {
                name = "libpipewire-module-echo-cancel";
                args =
                  {
                    "library.name" = "aec/libspa-aec-webrtc";
                    "monitor.mode" = true;
                    "aec.args" = {
                      "webrtc.gain_control" = false;
                      "webrtc.high_pass_filter" = true;
                      "webrtc.noise_suppression" = true;
                    };
                    "capture.props" = {
                      "node.name" = "echo_cancel.capture";
                      "node.description" = "Echo Cancel Capture";
                      "node.passive" = true;
                      # Capture is a stream, not a selectable mic.
                      "media.class" = "Stream/Input/Audio";
                    } // lib.optionalAttrs (cfg.echoCancelCaptureTarget != null) {
                      "node.target" = cfg.echoCancelCaptureTarget;
                      # If the target mic vanishes (unplugged, re-enumerated by
                      # a different dock), stay unlinked instead of silently
                      # capturing from whatever happens to be default — a
                      # cancelled mic quietly fed by the wrong hardware is
                      # worse than one that visibly produces no audio.
                      "node.dont-fallback" = true;
                      "node.linger" = true;
                    };
                    "source.props" = {
                      "node.name" = "echo_cancel.source";
                      "node.description" = "Echo Cancelled Microphone";
                      # Above raw C270 (2200), below Bluetooth mic (2500).
                      "priority.session" = 2300;
                      "priority.driver" = 2300;
                    };
                  };
              }
            ];
          };
        };
      in
      {
        packages = with pkgs; [
          alsa-utils
          pamixer
          pavucontrol
          playerctl
          pulseaudioFull
        ];

        homeManager = lib.optionalAttrs (cfg.enableEchoCancel && !lk.enable) {
          # Sticky WirePlumber defaults can keep the built-in mic selected even
          # when echo_cancel.source has higher priority. Re-assert after login.
          systemd.user.services.echo-cancel-default-source = {
            Unit = {
              Description = "Prefer PipeWire echo-cancelled microphone";
              After = [
                "pipewire.service"
                "pipewire-pulse.service"
                "wireplumber.service"
              ];
            };
            Service = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStart = pkgs.writeShellScript "echo-cancel-default-source" ''
                set -euo pipefail
                for _ in $(seq 1 40); do
                  if ${pkgs.pulseaudio}/bin/pactl list short sources 2>/dev/null \
                    | ${pkgs.gnugrep}/bin/grep -q $'^[^[:space:]]\+\techo_cancel\\.source\t'; then
                    ${pkgs.pulseaudio}/bin/pactl set-default-source echo_cancel.source
                    exit 0
                  fi
                  sleep 0.5
                done
                exit 0
              '';
            };
            Install.WantedBy = [ "default.target" ];
          };
        };

        nixos = {
          hardware.bluetooth.enable = cfg.enableBluetooth;
          services.blueman.enable = cfg.enableBluetooth;

          security.rtkit.enable = true;

          assertions = [
            {
              assertion = !lk.enable || (
                !cfg.enableEchoCancel
                && cfg.echoCancelCaptureTarget == null
                && cfg.preferredSourceMatch == null
                && cfg.disabledSourceMatches == [ ]
              );
              message = "audio.locked replaces enableEchoCancel/echoCancelCaptureTarget/preferredSourceMatch/disabledSourceMatches; unset them.";
            }
          ];

          services.pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;

            package = lib.mkIf lk.enable lockedPipewire;

            extraConfig.pipewire = echoCancelModule // lockedEchoCancelModule;

            wireplumber = {
              enable = true;
              # WirePlumber often picks output-only profiles on laptop HDA
              # codecs, which hides the internal microphone entirely.
              extraConfig = {
                "51-alsa-duplex-profile" = {
                  "monitor.alsa.rules" = [
                    {
                      matches = [
                        { "device.name" = "~alsa_card.pci-[0-9a-f_.]+$"; }
                      ];
                      actions = {
                        update-props = {
                          "device.profile" = "output:analog-stereo+input:analog-stereo";
                        };
                      };
                    }
                  ];
                };
              } // preferredSourceConfig // bluetoothPriorityConfig // disabledSourceConfig
                // hiddenAecTargetConfig // lockedWireplumberConfig;
            };
          };
        };
      };
  };
}
