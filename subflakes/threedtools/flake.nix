{
  description = "threedtools";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "threedtools";

    output =
      { pkgs, ... }:
      {
        packages = with pkgs; [
          freecad
          blender
          bambu-studio
        ];

        homeManager = { };

        nixos = {
          # nixpkgs bug: vtk/generic.nix renames the VTK::pegtl module target to
          # VTK::vtkpegtl for version < 9.6 (to dodge a target-name clash with
          # openusd's own pegtl target), but the VTK_MODULE_USE_EXTERNAL_VTK_*
          # cmake flag that's meant to disable the external PEGTL search picks
          # the un-renamed name for those same versions, so it never actually
          # applies to the renamed module and the build fails looking for a
          # system PEGTL. Add the correctly-named flag so freecad's vtk builds.
          nixpkgs.overlays = [
            (final: prev: {
              vtk = prev.vtk.overrideAttrs (old: {
                cmakeFlags = old.cmakeFlags ++ [
                  (final.lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_vtkpegtl" false)
                ];
              });
            })
          ];
        };
      };
  };
}
