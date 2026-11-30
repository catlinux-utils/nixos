{
  description = "nix";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    bluevein.url = "github:meowrch/BlueVein";

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      bluevein,
      ...
    }@inputs:
    {
      nixosConfigurations = import ./hosts {
        inherit
          inputs
          nixpkgs
          home-manager
          bluevein
          ;
      };
    };
}
