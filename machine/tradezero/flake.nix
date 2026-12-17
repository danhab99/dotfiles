{
  description = "Laptop NixOS configuration";

  inputs = {
    # === Modules flake (provides all shared inputs) ===

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:nixos/nixos-hardware";

    all-packages.url = "path:../../subflakes/all-packages";
    appimage.url = "path:../../subflakes/appimage";
    atop.url = "path:../../subflakes/atop";
    audio.url = "path:../../subflakes/audio";
    bitwarden.url = "path:../../subflakes/bitwarden";
    blank.url = "path:../../subflakes/blank";
    changelog.url = "path:../../subflakes/changelog";
    claude.url = "path:../../subflakes/claude";
    cli-notes.url = "path:../../subflakes/cli-notes";
    comfyui.url = "path:../../subflakes/comfyui";
    csharp.url = "path:../../subflakes/csharp";
    cursor.url = "path:../../subflakes/cursor";
    default.url = "path:../../subflakes/default";
    docker.url = "path:../../subflakes/docker";
    droid-packages.url = "path:../../subflakes/droid-packages";
    duh.url = "path:../../subflakes/duh";
    essential-packages.url = "path:../../subflakes/essential-packages";
    ev-cmd.url = "path:../../subflakes/ev-cmd";
    firefox.url = "path:../../subflakes/firefox";
    fixit-loop.url = "path:../../subflakes/fixit-loop";
    font.url = "path:../../subflakes/font";
    fortivpn.url = "path:../../subflakes/fortivpn";
    fzf.url = "path:../../subflakes/fzf";
    g600.url = "path:../../subflakes/g600";
    gestures.url = "path:../../subflakes/gestures";
    git.url = "path:../../subflakes/git";
    gitlab.url = "path:../../subflakes/gitlab";
    gnupg.url = "path:../../subflakes/gnupg";
    go.url = "path:../../subflakes/go";
    i18n.url = "path:../../subflakes/i18n";
    i3.url = "path:../../subflakes/i3";
    jenkins.url = "path:../../subflakes/jenkins";
    kdeconnect.url = "path:../../subflakes/kdeconnect";
    kvm-switch.url = "path:../../subflakes/kvm-switch";
    libreoffice.url = "path:../../subflakes/libreoffice";
    meshtastic.url = "path:../../subflakes/meshtastic";
    mk.url = "path:../../subflakes/mk";
    my-nix-flake.url = "path:../../subflakes/my-nix-flake";
    n8n.url = "path:../../subflakes/n8n";
    neovim.url = "path:../../subflakes/neovim";
    nextjs.url = "path:../../subflakes/nextjs";
    nginx.url = "path:../../subflakes/nginx";
    nightshift.url = "path:../../subflakes/nightshift";
    nix.url = "path:../../subflakes/nix";
    nixos-packages.url = "path:../../subflakes/nixos-packages";
    node.url = "path:../../subflakes/node";
    nvidia.url = "path:../../subflakes/nvidia";
    obs.url = "path:../../subflakes/obs";
    ollama.url = "path:../../subflakes/ollama";
    openclaw.url = "path:../../subflakes/openclaw";
    opencode.url = "path:../../subflakes/opencode";
    polybar.url = "path:../../subflakes/polybar";
    printing.url = "path:../../subflakes/printing";
    python.url = "path:../../subflakes/python";
    qmk.url = "path:../../subflakes/qmk";
    ranger.url = "path:../../subflakes/ranger";
    react.url = "path:../../subflakes/react";
    redshift.url = "path:../../subflakes/redshift";
    rescue.url = "path:../../subflakes/rescue";
    rofi.url = "path:../../subflakes/rofi";
    rtlsdr.url = "path:../../subflakes/rtlsdr";
    rust.url = "path:../../subflakes/rust";
    sddm.url = "path:../../subflakes/sddm";
    secrets.url = "path:../../subflakes/secrets";
    shimeji.url = "path:../../subflakes/shimeji";
    slack.url = "path:../../subflakes/slack";
    soulseek.url = "path:../../subflakes/soulseek";
    ssh.url = "path:../../subflakes/ssh";
    steam.url = "path:../../subflakes/steam";
    thinkpad.url = "path:../../subflakes/thinkpad";
    threedtools.url = "path:../../subflakes/threedtools";
    timezone.url = "path:../../subflakes/timezone";
    tmux.url = "path:../../subflakes/tmux";
    tty.url = "path:../../subflakes/tty";
    urxvt.url = "path:../../subflakes/urxvt";
    vbox.url = "path:../../subflakes/vbox";
    vim.url = "path:../../subflakes/vim";
    virtualbox.url = "path:../../subflakes/virtualbox";
    vox.url = "path:../../subflakes/vox";
    vscode.url = "path:../../subflakes/vscode";
    watchdog.url = "path:../../subflakes/watchdog";
    wireguard.url = "path:../../subflakes/wireguard";
    worktrees.url = "path:../../subflakes/worktrees";
    xdg.url = "path:../../subflakes/xdg";
    xorg.url = "path:../../subflakes/xorg";
    zoxide.url = "path:../../subflakes/zoxide";
    zsh.url = "path:../../subflakes/zsh";
  };

  outputs = inputs: {
    nixosConfigurations.subflake = import ../output.nix inputs {
      hardware-configuration = ./hardware-configuration.nix;

      hostCfg = {
        name = "tradezero";
        system = "x86_64-linux";

        users = {
          dan.enable = true;
        };

        module = {
          appimage.enable = true;
          docker.enable = true;
          font.enable = true;
          fzf.enable = true;
          git = {
            enable = true;
            signingKey = "0x3236F7B0CAE0ECE2";
            email = "dhabot@tradezerofintech.com";
          };
          gnupg.enable = true;
          i18n.enable = true;
          i3 = {
            enable = true;
            extraKeybindings = {
              "Mod4+Ctrl+Return" = "exec rm /tmp/workdir && urxvt";
              "Mod4+Shift+d" = "exec /home/dan/.screenlayout/restart.sh";
              "Mod4+Shift+m" = "exec /home/dan/.screenlayout/mobile.sh";
            };

            screen = [
              "DP-2-2"
              "DP-2-1"
              "DP-2-3"
            ];

            defaultLayoutScript = "auto.sh";
            fontSize = 12.0;
          };
          polybar = {
            enable = true;
            polybarConfig = ./polybar.ini;
          };
          nix.enable = true;
          ollama = {
            enable = true;
            models = [
              "nomic-embed-text"
              "codegemma:2b-code-v1.1-fp16"
              "embeddinggemma"
              "gemma3:4b"
              "mistral:text"
              "qwen3:4b-instruct-2507-fp16"
              "qwen3:4b-thinking-2507-fp16"
            ];
          };
          printing.enable = true;
          sddm.enable = true;
          secrets.enable = true;
          shimeji = {
            enable = true;
            characters = {
              Shimeji = ../../subflakes/shimeji/characters/Shimeji;
            };
          };
          ssh.enable = true;
          steam.enable = false;
          threedtools.enable = false;
          timezone.enable = true;
          urxvt.enable = true;
          xorg = {
            enable = true;
            videoDrivers = [
              "displaylink"
              "modesetting"
            ];
            extraConfig = ''
              urxvt*depth: 0
              urxvt*transparent: true
              urxvt*tintColor: #525252
            '';
            fontSize = 16;
            serverConfig = ''
              Section "InputClass"
              Identifier "keyboard-all"
              Option "XkbOptions" "terminate:ctrl_alt_bksp"
              EndSection
            '';
          };
          zoxide.enable = true;
          zsh = {
            enable = true;
            extraAliases = {
              restart-display = "sudo systemctl restart display-manager.service";
              usb-status = "bash /etc/nixos/scripts/usb-status.sh";
              usb-watch = "bash /etc/nixos/scripts/usb-watch.sh";
            };
          };
          thinkpad.enable = true;
          ranger.enable = true;
          audio = {
            enable = true;
            # BlueZ stays up for non-audio devices; locked mode creates no
            # Bluetooth audio nodes.
            enableBluetooth = true;
            # Apps get exactly one speaker and one mic: the echo-cancelled
            # pair over the ThinkPad's built-in speaker and mic (same codec
            # clock, so AEC works). Every other card, BT audio device, and
            # sink monitor is hidden; runtime device choices aren't kept.
            locked = {
              enable = true;
              card = "alsa_card.pci-0000_00_1f.3";
              sink = "alsa_output.pci-0000_00_1f.3.analog-stereo";
              source = "alsa_input.pci-0000_00_1f.3.analog-stereo";
              # 0.25 in wpctl = Capture +23.25 dB, Internal Mic Boost 0 dB.
              # Measured with the speaker at 100% playing -1 dBFS noise:
              # 0.4 clipped 20% of raw mic samples, 0.3 1.1%, 0.25 0.03%.
              # Any boost step clips on the codec's ~140 Hz hum floor.
              sourceVolume = 0.015625;
            };
          };
          obs.enable = true;
          nightshift.enable = true;
          neovim.enable = true;
          watchdog.enable = false;
          vscode.enable = true;
          tmux.enable = true;
          cli-notes = {
            enable = true;
          };
          xdg.enable = true;
          redshift.enable = true;
          vox = {
            enable = true;
            # Raw mic is hidden from Pulse clients (ffmpeg -f pulse) in locked audio.
            inputMic = "echo_cancel.source";
          };
          nginx.enable = true;
          fortivpn = {
            enable = true;
          };
          rofi.enable = true;
          firefox.enable = true;
          virtualbox.enable = true;
          slack.enable = true;
          cursor.enable = true;
          opencode.enable = true;
          gitlab.enable = true;
          kvm-switch.enable = true;
          claude.enable = true;
          libreoffice.enable = true;
          duh.enable = true;

          all-packages.enable = true;
          nixos-packages.enable = true;
          essential-packages.enable = true;
        };

        packages =
          pkgs: with pkgs; [
            twingate
          ];

        raw = { pkgs, lib, ... }: {
          boot.extraModulePackages = [ pkgs.linuxPackages.evdi ];
          boot.kernelModules = [ "evdi" ];

          # Systemd service for on-demand USB controller reset
          systemd.services.reset-usb = {
            description = "Reset xHCI USB controller to recover from stuck devices";
            serviceConfig = {
              Type = "oneshot";
              ExecStart = "/bin/sh /etc/nixos/scripts/reset-usb.sh";
            };
          };

          # autorandr's package installs 40-monitor-hotplug.rules via
          # services.udev.packages; environment.etc mkForce loses that merge
          # (verified live after reboot — rule still present). Neutralize the
          # unit so DRM "change" → systemctl start is a no-op. Manual
          # `autorandr` CLI and Mod4+Shift+d (.screenlayout) still work.
          systemd.services.autorandr = {
            wantedBy = lib.mkForce [ ];
            serviceConfig = {
              ExecStart = lib.mkForce "${pkgs.coreutils}/bin/true";
            };
          };

          # thinkpad's 1min USB re-enforce timer is removed; kvm-switch owns
          # periodic re-enforce. Mask any leftover unit name from older gens.
          systemd.timers.usb-power-management-enforce.enable = lib.mkForce false;
          systemd.services.usb-power-management-enforce.enable = lib.mkForce false;
          # Old thinkpad oneshot still present and fails activation (no flock PATH).
          systemd.services.usb-power-management-disable.enable = lib.mkForce false;

          # XFCE otherwise re-applies displays.xml (AutoEnableProfiles=ALWAYS)
          # and fights arandr; KVM duplicate EDIDs make that especially bad.
          home-manager.users.dan.xfconf.settings.displays = {
            AutoEnableProfiles = 0;
            Notify = 0;
            "Default/eDP-1/Active" = false;
          };

          # WORK MACHINE: never allow a compositor. Picom after KVM/USB blips
          # has pegged X at 100% mid-session (calls). docs/kvm-display-seizure.md
          home-manager.users.dan.systemd.user.services.no-compositor-guard = {
            Unit = {
              Description = "Keep X compositor-free (tradezero work / calls)";
              After = [ "graphical-session-pre.target" ];
              PartOf = [ "graphical-session.target" ];
            };
            Service = {
              Type = "simple";
              ExecStart = pkgs.writeShellScript "no-compositor-guard" ''
                set -euo pipefail
                while true; do
                  pkill -x picom 2>/dev/null || true
                  pkill -x xcompmgr 2>/dev/null || true
                  pkill -x compton 2>/dev/null || true
                  sleep 1
                done
              '';
              Restart = "always";
              RestartSec = 1;
            };
            Install = {
              WantedBy = [ "graphical-session.target" ];
            };
          };

          home-manager.users.dan.home.file = {
            ".config/autostart/autorandr.desktop".text = ''
              [Desktop Entry]
              Hidden=true
            '';

            # Canonical dock layout — used by Mod4+Shift+d / auto.sh.
            # left=DP-2-2, center=DP-2-1, right=DP-2-3 @ 1080p.
            ".screenlayout/auto.sh" = {
              executable = true;
              text = ''
                #!/usr/bin/env bash
                set -euo pipefail
                # DisplayLink USB dock (DVI-I-* on provider "displaylink").
                if xrandr --listproviders | grep -qi displaylink; then
                  xrandr --setprovideroutputsource 1 0 2>/dev/null \
                    || xrandr --setprovideroutputsource 2 0
                  mapfile -t dl_outs < <(xrandr --query | awk '/^DVI-I-.* connected/ { print $1 }')
                  for out in "''${dl_outs[@]}"; do
                    xrandr --addmode "$out" 1920x1080 2>/dev/null || true
                  done
                  if ((''${#dl_outs[@]} >= 2)); then
                    xrandr \
                      --output eDP-1 --off \
                      --output "''${dl_outs[0]}" --mode 1920x1080 --pos 0x0 --rotate normal \
                      --output "''${dl_outs[1]}" --mode 1920x1080 --pos 1920x0 --rotate normal --primary
                    systemctl --user restart polybar.service 2>/dev/null || true
                    exit 0
                  fi
                fi
                # TB3 / KVM MST dock (DP-2-*).
                xrandr --query | awk '/^DP-[0-9]+-[0-9]+ connected/ { print $1 }' | while read -r out; do
                  xrandr --addmode "$out" 1920x1080 2>/dev/null || true
                done
                xrandr \
                  --output eDP-1 --off \
                  --output DP-2-2 --mode 1920x1080 --pos 0x0 --rotate normal \
                  --output DP-2-1 --mode 1920x1080 --pos 1920x0 --rotate normal \
                  --output DP-2-3 --mode 1920x1080 --pos 3840x0 --rotate normal --primary
                systemctl --user restart polybar.service 2>/dev/null || true
              '';
            };

            ".screenlayout/mobile.sh" = {
              executable = true;
              text = ''
                #!/usr/bin/env bash
                set -euo pipefail
                # Undocked / laptop-only. Used by display-seizure-watchdog and Mod4+Shift+m.
                xrandr --output eDP-1 --primary --mode 1920x1080 --pos 0x0 --rotate normal \
                  --output DP-2-1 --off \
                  --output DP-2-2 --off \
                  --output DP-2-3 --off \
                  --output DP-1 --off \
                  --output HDMI-1 --off \
                  --output DVI-I-1 --off \
                  --output DVI-I-2 --off 2>/dev/null || \
                xrandr --output eDP-1 --primary --auto
              '';
            };

            ".screenlayout/3screens.sh" = {
              executable = true;
              text = ''
                #!/usr/bin/env bash
                exec "$(dirname "$0")/auto.sh"
              '';
            };

            ".screenlayout/restart.sh" = {
              executable = true;
              text = ''
                #!/usr/bin/env bash
                set -euo pipefail
                exec "$(dirname "$0")/auto.sh"
              '';
            };
          };

          services = {
            twingate = {
              enable = true;
            };
            blueman.enable = true;

            # Configure TLP to completely disable USB autosuspend

            autorandr.enable = true;
            # Do NOT enable matchEdid: the KVM stamps the same EDID serial on
            # two U240CAs, and autorandr's match-edid keys on serial, so it
            # swaps DP-*-1 with DP-*-2.

            # KVM EDID on one port omits CTA VIC 16 (1080p). Steal the mode
            # from a sibling output before autorandr applies the profile.
            autorandr.hooks.predetect."ensure-1080p" = ''
              set -eu
              ${pkgs.xrandr}/bin/xrandr --query \
                | ${pkgs.gawk}/bin/awk '/^DP-[0-9]+-[0-9]/ connected/ { print $1 }' \
                | while read -r out; do
                    ${pkgs.xrandr}/bin/xrandr --addmode "$out" 1920x1080 2>/dev/null || true
                  done
            '';

            autorandr.profiles =
              let
                # Live KVM-emulated U240CA EDIDs (DP-2-1 lacks VIC 16 / 0x90).
                home = {
                  "DP-2-1" = "00ffffffffffff0026130024010000000f23010380351e782aee91a3544c99260f5054210800010101010101010101010101010101016a5e00a0a0a0295030203500132b2100001a000000fc005532343043410a202020202020000000ff000a202020202020202020202020000000fd0030781eb43c000a202020202020013502032cf241002309070783010000e200d5e305c00067030c001000187867d85dc401788000e6060501626200567600a0a0a02d5030203500132b2100001ec89d00a0a0a02d5030203500132b2100001e00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000006b";
                  "DP-2-2" = "00ffffffffffff0026130024010000000f23010380351e782aee91a3544c99260f5054210800010101010101010101010101010101016a5e00a0a0a0295030203500132b2100001a000000fc005532343043410a202020202020000000ff000a202020202020202020202020000000fd0030781eb43c000a202020202020013502032cf241902309070783010000e200d5e305c00067030c001000187867d85dc401788000e6060501626200567600a0a0a02d5030203500132b2100001ec89d00a0a0a02d5030203500132b2100001e0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000db";
                  "DP-2-3" = "00ffffffffffff0026130024020000000f23010380351e782b5239ad4e3ca623115054210800010101010101010101010101010101016a5e00a0a0a0295030203500132b2100001a000000fc005532343043410a202020202020000000ff000a202020202020202020202020000000fd0030781eb43c000a2020202020200127020335f241002309070783010000e200d5e305c00067030c001000187867d85dc401788000681a00000101307800e6060501626200567600a0a0a02d5030203500132b2100001ec89d00a0a0a02d5030203500132b2100001e000000000000000000000000000000000000000000000000000000000000000000000000000036";
                };

                embedded = {
                  "eDP-1" = "00ffffffffffff0009e5d60800000000251d0104a51f1178031ef5965d5b91291c505400000001010101010101010101010101010101c0398018713828403020360035ae1000001a000000000000000000000000000000000000000000fe00424f452043510a202020202020000000fe004e5631343046484d2d4e34550a0011";
                };
              in
              {
                home = {
                  fingerprint = home // embedded;

                  config = {
                    "eDP-1" = { enable = false; };

                    # Physical: left=DP-2-2, center=DP-2-1, right=DP-2-3
                    "DP-2-2" = {
                      enable = true;
                      mode = "1920x1080";
                      position = "0x0";
                      rotate = "normal";
                    };

                    "DP-2-1" = {
                      enable = true;
                      mode = "1920x1080";
                      position = "1920x0";
                      rotate = "normal";
                    };

                    "DP-2-3" = {
                      enable = true;
                      mode = "1920x1080";
                      position = "3840x0";
                      rotate = "normal";
                      primary = true;
                    };
                  };
                };

                mobile = {
                  fingerprint = embedded;
                  config = {
                    "eDP-1" = { enable = true; primary = true; mode = "1920x1080"; position = "0x0"; };
                  };
                };
              };

          };
        };
      };
    };
  };
}
