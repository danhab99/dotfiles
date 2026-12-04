{
  description = "comfyui";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Pinned: comfyui 0.37.0 (withManager API) from the pre-update nixpkgs. Bump deliberately.
    nixpkgs-comfyui.url = "github:nixos/nixpkgs/6510408d147d8c5e6d76043e899e9251756f6a75";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "comfyui";

    options =
      { lib }:
      with lib;
      {
        enableGpu = mkOption {
          type = types.bool;
          default = true;
          description = "Use the nvidia GPU (via CUDA) for inference instead of CPU.";
        };
        enableManager = mkOption {
          type = types.bool;
          default = true;
          description = "Bundle ComfyUI-Manager for installing custom nodes from the UI.";
        };
        dataDir = mkOption {
          type = types.str;
          description = "Directory holding models, custom nodes, inputs and outputs.";
          default = "/var/lib/comfyui";
        };
        port = mkOption {
          type = types.port;
          default = 8188;
          description = "Port ComfyUI listens on (reverse-proxied by nginx).";
        };
        models = mkOption {
          type = types.listOf (
            types.submodule {
              options = {
                name = mkOption { type = types.str; };
                url = mkOption { type = types.str; };
                hash = mkOption { type = types.str; };
                installPaths = mkOption { type = with types; either str (listOf str); };
              };
            }
          );
          default = [ ];
          description = "Models to download into dataDir/models (plain files, not the Nix store).";
        };
      };

    output =
      { cfg, pkgs, lib, nixpkgs-comfyui, ... }:
      let
        # services.comfyui's torch is built with the ambient nixpkgs.config.cudaSupport,
        # which the nvidia subflake pins to false (to avoid forcing CUDA rebuilds of every
        # other torch-dependent subflake, e.g. ollama's whisper/pyannote stack). Build a
        # separate cudaSupport instantiation just for this package, from a pinned nixpkgs,
        # instead of flipping that flag globally.
        comfyuiPkgs = import nixpkgs-comfyui {
          inherit (pkgs.stdenv.hostPlatform) system;
          config = {
            allowUnfree = true;
            cudaSupport = cfg.enableGpu;
          };
        };
        comfyui = comfyuiPkgs.comfyui.override { withManager = cfg.enableManager; };

        # Models are multi-GB, so keep them out of the Nix store (small NVMe) and download
        # them straight into dataDir. Each file is sha256-checked; a matching copy left in
        # the store by an earlier fetchurl is copied instead of re-downloaded.
        fetchModelsScript = pkgs.writeShellScript "comfyui-fetch-models" ''
          set -euo pipefail
          fetch_model() {
            local dest="$1" url="$2" sha="$3" name="$4"
            if [[ -f "$dest" && ! -L "$dest" ]]; then return 0; fi
            mkdir -p "$(dirname "$dest")"
            rm -f "$dest"
            local tmp="$dest.part" src
            for src in ${builtins.storeDir}/*-"$name"; do
              if [[ -f "$src" ]] && echo "$sha  $src" | sha256sum --quiet -c 2>/dev/null; then
                echo "copying $name from $src"
                cp --no-preserve=all "$src" "$tmp"
                break
              fi
            done
            if [[ ! -f "$tmp" ]] || ! echo "$sha  $tmp" | sha256sum --quiet -c 2>/dev/null; then
              echo "downloading $name"
              curl -L --fail --retry 5 -C - -o "$tmp" "$url"
            fi
            echo "$sha  $tmp" | sha256sum --quiet -c || { echo "hash mismatch: $name" >&2; rm -f "$tmp"; return 1; }
            mv "$tmp" "$dest"
          }
          link_model() {
            mkdir -p "$(dirname "$2")"
            [[ -f "$2" && ! -L "$2" ]] || { rm -f "$2"; ln "$1" "$2"; }
          }
          ${lib.concatMapStrings
            (m:
              let
                sha = builtins.convertHash { hash = m.hash; toHashFormat = "base16"; };
                paths = map (p: "${cfg.dataDir}/models/${p}/${m.name}") (lib.toList m.installPaths);
              in
              "fetch_model ${lib.escapeShellArgs [ (builtins.head paths) m.url sha m.name ]}\n"
              + lib.concatMapStrings (p: "link_model ${lib.escapeShellArgs [ (builtins.head paths) p ]}\n") (builtins.tail paths))
            cfg.models}
        '';
      in
      {
        packages = [ ];

        nixos = {
          module.nvidia.enable = lib.mkForce cfg.enableGpu;

          services.comfyui = {
            enable = true;
            # The system's (newer) services.comfyui module calls
            # `package.override { extraPackages = ...; }`, which the pinned package doesn't
            # accept. Make override a no-op so the pinned build is used as-is.
            package = comfyui // { override = _: comfyui; };
            # withManager only installs the package; ComfyUI loads it only with this flag.
            extraArgs = lib.optional cfg.enableManager "--enable-manager";
            dataDir = cfg.dataDir;
            port = cfg.port;
          };

          # Upstream creates dataDir via tmpfiles, which can run before a `nofail` mount and
          # isn't re-run when the disk changes. This must be its own unit: comfyui.service has
          # BindPaths=dataDir, so even a "+" ExecStartPre fails there while dataDir is missing.
          systemd.services.comfyui-data-dir = {
            description = "Create ${cfg.dataDir}";
            requiredBy = [ "comfyui.service" ];
            before = [ "comfyui.service" ];
            unitConfig.RequiresMountsFor = [ cfg.dataDir ];
            serviceConfig = {
              Type = "oneshot";
              ExecStart = "${pkgs.coreutils}/bin/install -d -m 0700 -o comfyui -g comfyui ${cfg.dataDir}";
            };
          };

          systemd.services.comfyui-models = lib.mkIf (cfg.models != [ ]) {
            description = "Download ComfyUI models into ${cfg.dataDir}/models";
            wantedBy = [ "multi-user.target" ];
            wants = [ "network-online.target" ];
            requires = [ "comfyui-data-dir.service" ];
            path = with pkgs; [ coreutils curl ];
            after = [ "network-online.target" "comfyui-data-dir.service" "comfyui.service" ];
            serviceConfig = {
              # simple + RemainAfterExit: `switch` doesn't block on multi-GB downloads, and a
              # changed model list still restarts the unit.
              Type = "simple";
              RemainAfterExit = true;
              ExecStart = fetchModelsScript;
              User = "comfyui";
              Group = "comfyui";
            };
          };

          module.nginx.virtualHosts."comfyui.localhost".port = cfg.port;
        };
      };
  };
}
