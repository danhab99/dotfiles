{
  description = "Workstation NixOS configuration";

  inputs = {
    # === Modules flake (provides all shared inputs) ===

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    axelera-driver.url = "github:danhab99/axelera-driver/copilot/add-nix-flake-package";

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
    dir-bind.url = "path:../../subflakes/dir-bind";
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
    my-packages.url = "path:../../subflakes/my-packages";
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
    smartgit.url = "path:../../subflakes/smartgit";
    soulseek.url = "path:../../subflakes/soulseek";
    ssh.url = "path:../../subflakes/ssh";
    steam.url = "path:../../subflakes/steam";
    systemd-jobs.url = "path:../../subflakes/systemd-jobs";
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
        name = "workstation";
        system = "x86_64-linux";

        users = {
          dan.enable = true;
        };

        module = {
          appimage.enable = true;
          docker = {
            enable = true;
            # dataRoot = "/data/docker";
            dataRoot = "/data/docker";
          };
          font.enable = true;
          fzf.enable = true;
          git = {
            enable = true;
            signingKey = "1DC36AE6EEEFDB55FE5D8874BAABD1E3FA0A9FB6";
            email = "dan.habot@gmail.com";
          };
          gnupg.enable = true;
          i18n.enable = true;
          i3 = {
            enable = true;
            # configFile = ./i3/config;
            screen = [
              "DP-4"
              "HDMI-0"
              "DP-0"
            ];
            defaultLayoutScript = "3screen.sh";
            fontSize = 14.0;
          };
          polybar = {
            enable = true;
            polybarConfig = ./polybar.ini;
          };
          nix.enable = true;
          comfyui = {
            enable = true;
            dataDir = "/data/comfyui";
            enableGpu = true;
            # Z-Image Turbo (text-to-image template). Hashes are the HF LFS sha256s.
            models =
              let
                zimg = path: "https://huggingface.co/Comfy-Org/Z-Image-Turbo/resolve/main/split_files/${path}";
              in
              [
                {
                  name = "z_image_turbo_bf16.safetensors";
                  url = zimg "diffusion_models/z_image_turbo_bf16.safetensors";
                  hash = "sha256-JAdhMFC4Cf/f8YpKyZr4Pqa5VEPs69+A4GSnnIJVdKY=";
                  installPaths = "diffusion_models";
                }
                {
                  name = "qwen_3_4b.safetensors";
                  url = zimg "text_encoders/qwen_3_4b.safetensors";
                  hash = "sha256-bGcUmFc6wvelUBUCzM6NKwjqbKL2YcRY5wjzazbt/Fo=";
                  installPaths = "text_encoders";
                }
                {
                  name = "ae.safetensors";
                  url = zimg "vae/ae.safetensors";
                  hash = "sha256-r8jignLNFds5GbrNtpGM6cHtIulssSxNXtD7qCNSnjg=";
                  installPaths = "vae";
                }

                # Qwen Image Edit 2511 (image-edit template)
                {
                  name = "qwen_image_edit_2511_bf16.safetensors";
                  url = "https://huggingface.co/Comfy-Org/Qwen-Image-Edit_ComfyUI/resolve/main/split_files/diffusion_models/qwen_image_edit_2511_bf16.safetensors";
                  hash = "sha256-rkLZJ7X6xPJ4uaiUVUxyfmGXJ6Y2IpdvLZViW+S84Iw=";
                  installPaths = "diffusion_models";
                }
                {
                  name = "qwen_2.5_vl_7b_fp8_scaled.safetensors";
                  url = "https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors";
                  hash = "sha256-y1Y22FKg6mqQdasb70lsDbeu8TwCNQVx44iuqVnFwLQ=";
                  installPaths = "text_encoders";
                }
                {
                  name = "qwen_image_vae.safetensors";
                  url = "https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/vae/qwen_image_vae.safetensors";
                  hash = "sha256-pwWA8CE+Z5Z+6clfBbtADo+wgwfgF6kkvzRBIj4CPR8=";
                  installPaths = "vae";
                }
              ];
          };
          ollama = {
            enable = true;
            repoDir = "/data/ollama";
            models = [
              "command-r:35b"
              "deepcoder:14b"
              "deepseek-r1:14b"
              "embeddinggemma"
              "gemma3:latest"
              "granite4.1:30b-q8_0"
              "llama3.1:8b"
              "mistral-small3.2:24b-instruct-2506-q8_0"
              "nemotron3:33b"
              "opencoder:8b"
              "qwen3.8:27b"
            ];
            enableGpu = true;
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
          ssh = {
            enable = true;
            enableFail2Ban = true;
          };
          steam.enable = true;
          threedtools.enable = true;
          timezone.enable = true;
          urxvt.enable = true;
          xorg = {
            enable = true;
            videoDrivers = [ "nvidia" ];
            # defaultScreenScript = "3screen.sh";
            extraConfig = ''
              urxvt*depth: 32
              urxvt*blurRadius: 10
              urxvt*transparent: true
              urxvt*tintColor: #525252
            '';
            fontSize = 21;
            serverConfig = ''
              Section "Device"
                Identifier "GPU0"
                Driver "nvidia"
                Option "AllowFlipping" "True"
                Option "TripleBuffer" "True"
                Option "ForceFullCompositionPipeline" "True"
              EndSection

              Section "Monitor"
                Identifier "HDMI-0"
                Option "PreferredMode" "2560x1440"
              EndSection

              Section "Monitor"
                Identifier "DP-0"
                Option "PreferredMode" "2560x1440"
                Option "LeftOf" "HDMI-0"
              EndSection

              Section "Monitor"
                Identifier "DP-4"
                Option "PreferredMode" "2560x1440"
                Option "LeftOf" "DP-1"
              EndSection

              Section "Screen"
                Identifier "Screen0"
                Device "GPU0"
                Option "AllowIndirectGLXProtocol" "True"
                Option "TripleBuffer" "True"
              EndSection
            '';
          };
          zoxide.enable = true;
          zsh.enable = true;
          neovim.enable = true;
          ranger.enable = true;
          rtlsdr.enable = true;
          nvidia.enable = true;
          obs.enable = true;
          vbox.enable = true;
          audio = {
            enable = true;
          };
          libreoffice.enable = true;
          gestures = {
            enable = true;
            devicePath = "/dev/input/by-path/pci-0000:00:14.0-usbv2-0:4.4.3:1.0-event-mouse";
          };
          watchdog.enable = true;
          vscode.enable = true;
          qmk.enable = true;
          tmux.enable = true;
          cli-notes = {
            enable = true;
          };
          xdg.enable = true;
          redshift.enable = true;
          wireguard = {
            enable = true;
            serverAddress = "10.100.0.1/24";
            allowedTCPPorts = [ 20080 ];
          };
          vox = {
            enable = true;
            inputMic = "alsa_input.usb-046d_0825_9476ED00-02.mono-fallback";
          };
          ev-cmd = {
            enable = true;
            devicePath = "/dev/input/by-id/usb-LingYao_ShangHai_Thumb_Keyboard_081820131130-event-kbd";
            deviceName = "LingYao ShangHai Thumb Keyboard";
          };
          g600 = {
            enable = true;
            devicePath = "/dev/input/by-id/usb-Logitech_Gaming_Mouse_G600_FED1B7EDC0960017-if01-event-kbd";
            deviceName = "Logitech Gaming Mouse G600 Keyboard";
          };
          # openclaw.enable = true;
          nginx.enable = true;
          n8n.enable = true;
          kdeconnect.enable = true;
          rofi.enable = true;
          firefox.enable = true;
          bitwarden.enable = true;
          soulseek.enable = true;
          jenkins.enable = true;
          atop.enable = true;
          opencode.enable = true;
          claude.enable = true;
          nightshift.enable = true;
          cursor.enable = true;
          duh.enable = true;

          all-packages.enable = true;
          nixos-packages.enable = true;
          my-packages.enable = true;

          dir-bind = {
            enable = true;
            binds =
              let
                bucket = dir: {
                  inherit dir;
                  dest = "bucket";
                };
              in
              [
                (bucket "Videos")
                (bucket "Music")
                (bucket "Pictures")
              ];
          };

          systemd-jobs = {
            enable = true;
            jobs =
              { pkgs }:
              [
                {
                  name = "full-system-backup";
                  packages = with pkgs; [
                    gnutar
                    gzip
                    findutils
                  ];
                  schedule = "*-*-* 04:00:00";

                  script = ''
                    set -eu

                    function cleanup_old_backups() {
                    ${pkgs.findutils}/bin/find /bucket/backup -type f -name "*.tar.gz" -mtime +15 -delete
                    }

                    function backup() {
                    ${pkgs.gnutar}/bin/tar -cz \
                    --exclude-caches \
                    --exclude="**/node_modules" \
                    --exclude="**/*[Cc]ache*" \
                    --exclude="/home/dan/Videos" \
                    --exclude="/home/dan/Pictures" \
                    --seek \
                    -f /bucket/backup/$1.$(date +%Y-%m-%d).tar.gz $2
                    }

                    cleanup_old_backups

                    backup Documents /home/dan/Documents &
                    backup Downloads /home/dan/Downloads &
                    backup open-webui /var/lib/open-webui &
                    backup etc /etc &
                    backup usr /usr &

                    wait
                  '';
                }
                {
                  script = "/home/dan/Music/download.sh";
                  packages = with pkgs; [
                    gnutar
                    gzip
                    findutils
                    scdl
                    ffmpeg_6-full
                    yt-dlp
                  ];
                  name = "download-music";
                  schedule = "*-*-* 02:00:00";
                }
              ];
          };
        };

        raw = {
          # Enable binfmt emulation for building ARM images
          boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

        };

        output = system: oi@{ nixpkgs, axelera-driver, ... }: modules: (nixpkgs.lib.nixosSystem {
          inherit system;

          modules = modules ++ [
            axelera-driver.nixosModules.default
          ];

          specialArgs = oi;
        });
      };
    };
  };
}
