{
  description = "comfyui";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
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
          description = "Models to fetch into the Nix store and symlink into dataDir/models.";
        };
      };

    output =
      { cfg, pkgs, lib, ... }:
      {
        packages = [ ];

        nixos = {
          module.nvidia.enable = lib.mkForce cfg.enableGpu;

          services.comfyui = {
            enable = true;
            package = pkgs.comfyui.override { withManager = cfg.enableManager; };
            dataDir = cfg.dataDir;
            port = cfg.port;
            models = cfg.models;
          };

          module.nginx.virtualHosts."comfyui.localhost".port = cfg.port;
        };
      };
  };
}
