{ ... }:

{
  nixos.modules.jovian = { ... }: {
    nixpkgs.overlays = [
      (final: prev: {
        jovianPackages = prev.jovianPackages // {
          steamos-manager = prev.jovianPackages.steamos-manager.overrideAttrs (oldAttrs: {

            patches = oldAttrs.patches ++ [
              ./0004-ally-x.patch
            ];
          });
          inputplumber = final.callPackage
            ({ inputplumber'
             , fetchFromGitHub
             , rustPlatform
             ,
             }:
              inputplumber'.overrideAttrs (oldAttrs: rec {
                version = "0.85.0";

                src = fetchFromGitHub {
                  owner = "ShadowBlip";
                  repo = "InputPlumber";
                  tag = "v${version}";
                  hash = "sha256-dEw7i8riihqUWiB46ywa33m+BI2wSX8Ornl+6nxru8Y=";
                };

                cargoDeps = rustPlatform.fetchCargoVendor {
                  inherit src;
                  hash = "sha256-N2LTTqux78FainGZ+02ZDKNWNpIXmyv55TMhnTU7iPM=";
                };
              }))
            {
              inputplumber' = prev.jovianPackages.inputplumber;
            };

        };

      })
    ];
  };
}
