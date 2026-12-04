{
  description = "ollama";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Pinned: crewai 1.15.18 breaks against nixpkgs 0490633 (aiosqlite 0.22, newer a2a/mcp APIs).
    nixpkgs-crewai.url = "github:nixos/nixpkgs/6510408d147d8c5e6d76043e899e9251756f6a75";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "ollama";

    options =
      { lib }:
        with lib;
        {
          repoDir = mkOption {
            type = types.str;
            description = "Directory for the ollama repository";
            default = "/var/lib/ollama";
          };
          models = mkOption {
            type = types.listOf types.str;
            description = "Default models to load";
            default = [ ];
          };
          enableGpu = mkOption {
            type = types.bool;
            default = false;
          };
        };

    output =
      { cfg
      , pkgs
      , lib
      , config
      , nixpkgs-crewai
      , ...
      }:
      {
        packages = with pkgs; [
          aichat
          argc
          (import nixpkgs-crewai { inherit (pkgs.stdenv.hostPlatform) system; }).crewai
        ];

        nixos = {
          module.nvidia.enable = lib.mkForce cfg.enableGpu;

          nixpkgs.config.permittedInsecurePackages = [ "python3.13-rapidocr-onnxruntime-1.4.4" ];

          nixpkgs.overlays = [
            (final: prev: {
              faiss = prev.faiss.overrideAttrs (old: {
                src = old.src.override {
                  hash = "sha256-p1YncYUUxld9iwFXXZ+lTxYgku8l+/K6dbxZx2EcJ6k=";
                };
              });

              python3Packages = prev.python3Packages.overrideScope (
                pyFinal: pyPrev: {
                  rapidocr-onnxruntime = pyPrev.rapidocr-onnxruntime.overrideAttrs (old: {
                    doCheck = false;
                    pytestCheckPhase = "echo 'skipping tests for rapidocr-onnxruntime'";
                  });

                  pyannote-audio = pyPrev.pyannote-audio.overridePythonAttrs (old: {
                    propagatedBuildInputs = (old.propagatedBuildInputs or [ ]) ++ [ pyPrev.omegaconf ];
                    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pyFinal.pythonRelaxDepsHook ];
                    pythonRelaxDeps = [ "torch" "torchcodec" ];
                    doCheck = false;
                  });

                  hyperpyyaml = pyPrev.hyperpyyaml.overridePythonAttrs (old: {
                    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pyFinal.pythonRelaxDepsHook ];
                    pythonRelaxDeps = [ "ruamel.yaml" ];
                    doCheck = false;
                  });
                }
              );
            })
          ];

          services.open-webui = {
            enable = true;
            environment = {
              "OLLAMA_BASE_URL" = "http://localhost:11434";
            };
            host = "0.0.0.0";
            port = 20080;
          };

          module.nginx.virtualHosts."openwebui.localhost".port = 20080;
          module.nginx.virtualHosts."n8n.localhost".port = 5678;

          services.ollama = {
            enable = true;
            package = if cfg.enableGpu then pkgs.ollama-cuda else pkgs.ollama-cpu;

            loadModels = cfg.models;
            modelsDir = cfg.repoDir;

            host = "0.0.0.0";
            user = "ollama";

            environmentVariables = {
              OLLAMA_CONTEXT_LENGTH = "32768";
              OLLAMA_FLASH_ATTENTION = "1";
              OLLAMA_HOST = "0.0.0.0";
              OLLAMA_KEEP_ALIVE = "-1";
              OLLAMA_KV_CACHE_TYPE = "q8_0";
              OLLAMA_MODELS = cfg.repoDir;
            };
          };

          # Upstream never creates a custom modelsDir. Do it at service start, not via
          # tmpfiles, which can run before a `nofail` mount. "+" = as root, unsandboxed.
          systemd.services.ollama = {
            unitConfig.RequiresMountsFor = [ cfg.repoDir ];
            serviceConfig.ExecStartPre = [
              "+${pkgs.coreutils}/bin/install -d -m 0700 -o ollama -g ollama ${cfg.repoDir}"
            ];
          };
        };
      };
  };
}
