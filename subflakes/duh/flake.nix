{
  description = "duh";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    duh.url = "github:danhab99/duh/main";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "duh";

    output =
      { pkgs, duh, ... }:
      {
        packages = with pkgs; [
          duh.packages.${pkgs.stdenv.hostPlatform.system}.duh # `duh`
          duh.packages.${pkgs.stdenv.hostPlatform.system}.studio # `duh-studio`
        ];

        homeManager = { };

        nixos = { };
      };
  };
}
