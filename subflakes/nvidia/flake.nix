{
  description = "nvidia";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "nvidia";

    output = { pkgs, config, lib, ... }: {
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

        environment.variables = {
          CUDA_PATH = "${pkgs.cudaPackages.cudatoolkit}";
        };
      };
    };
  };
}
