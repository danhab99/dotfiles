{
  description = "nvidia";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "nvidia";

    options = { lib }: with lib; {
      faultReboot = {
        enable = mkEnableOption "auto-reboot when an NVIDIA GPU hits an unrecoverable fault (Xid 79 fallen off the bus / Xid 154 reboot required)";
        maxReboots = mkOption {
          type = types.int;
          default = 3;
          description = "Stop auto-rebooting after this many fault-reboots inside windowHours (boot-loop guard).";
        };
        windowHours = mkOption {
          type = types.int;
          default = 6;
        };
      };
    };

    output = { pkgs, config, lib, cfg, ... }: {
      homeManager.programs.zsh.shellAliases = lib.mkIf cfg.faultReboot.enable {
        gpu-faults = "journalctl -t gpu-fault-watchdog --no-pager -n 50; journalctl -k --no-pager -g 'PCIe Bus Error|Xid' -n 50";
      };

      packages = with pkgs; [
        nvtopPackages.full
        cudaPackages.cudatoolkit
        cudaPackages.cuda_nvcc
        cudaPackages.cuda_cudart
        cudaPackages.libcublas
        cudaPackages.libcufft
        cudaPackages.libcurand
        cudaPackages.libcusparse
        cudaPackages.libcusolver
        cudaPackages.cudnn
      ];

      nixos = {
        nixpkgs.config = {
          cudaSupport = false;
          allowUnfree = true;
        };

        hardware.graphics = {
          enable = true;
        };

        hardware.nvidia = {
          modesetting.enable = true;
          powerManagement.enable = true;
          open = false;
          nvidiaSettings = true;

          package = config.boot.kernelPackages.nvidiaPackages.stable;
        };

        systemd.services.gpu-fault-watchdog = lib.mkIf cfg.faultReboot.enable {
          description = "Reboot on unrecoverable NVIDIA GPU fault (with boot-loop guard)";
          wantedBy = [ "multi-user.target" ];
          path = with pkgs; [ systemd coreutils gawk bash ];
          environment = {
            MAX_REBOOTS = toString cfg.faultReboot.maxReboots;
            WINDOW_SEC = toString (cfg.faultReboot.windowHours * 3600);
            GRACE_SEC = "30";
            FORCE_AFTER_SEC = "180";
          };
          serviceConfig = {
            ExecStart = "${pkgs.bash}/bin/bash ${./files/gpu-fault-watchdog.sh}";
            StateDirectory = "gpu-fault-watchdog";
            StateDirectoryMode = "0755";
            SyslogIdentifier = "gpu-fault-watchdog";
            Restart = "always";
            RestartSec = 5;
          };
        };

        environment.variables = {
          CUDA_PATH = "${pkgs.cudaPackages.cudatoolkit}";
        };
      };
    };
  };
}
