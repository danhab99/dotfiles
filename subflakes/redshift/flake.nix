{
  description = "redshift";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = inputs: import ../output.nix inputs {
    name = "redshift";

    output =
      { pkgs, ... }:
      {
        packages = with pkgs; [
          redshift
        ];

        homeManager = {
          services.redshift = {
            enable = true;

            provider = "geoclue2";

            temperature = {
              day = 4000;
              night = 3000;
            };

            settings = {
              redshift = {
                adjustment-method = "randr";
                brightness-day = "1";
                brightness-night = "1";
              };
              randr = { };
            };
          };
        };

        nixos =
          let
            # geoclue >= 2.7 needs an [ip] section to enable GeoIP; the NixOS
            # module doesn't generate one, so wired-only machines never get a
            # location. "ichnaea" reuses the wifi source's URL (beaconDB),
            # which falls back to IP lookup when no wifi APs are visible.
            ipConf = ''
              [ip]
              enable=true
              method=ichnaea
            '';
          in
          {
            services.geoclue2 = {
              enable = true;
              enableWifi = true;
              submitData = false;
            };

            environment.etc."geoclue/conf.d/90-ip.conf".text = ipConf;
            systemd.services.geoclue.restartTriggers = [ ipConf ];
          };
      };
  };
}
