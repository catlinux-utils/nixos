{
  inputs,
  nixpkgs,
  home-manager,
  bluevein,
}:
let
  system = "x86_64-linux";

  hostNames = builtins.sort (a: b: a < b) (
    builtins.filter (name: builtins.pathExists ./${name}/config-modules.nix) (
      builtins.attrNames (builtins.readDir ./.)
    )
  );

  hosts = builtins.listToAttrs (
    map (name: {
      name = name;
      value = import ./${name}/config-modules.nix;
    }) hostNames
  );

  makeNixosConfiguration =
    hostName:
    let
      vars = hosts.${hostName};
    in
    nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs vars; };
      modules = [
        ./${hostName}/hardware-configuration.nix
        ../system
        bluevein.nixosModules.default
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.extraSpecialArgs = { inherit inputs vars; };
          home-manager.users.${vars.user} = {
            imports = [ ../home ];
          };
        }
      ];
    };

in
builtins.listToAttrs (
  map (name: {
    inherit name;
    value = makeNixosConfiguration name;
  }) hostNames
)
