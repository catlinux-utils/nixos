{
  pkgs,
  inputs,
  vars,
  lib,
  config,
  ...
}:

{

  image.modules.iso = { lib, config, ... }: {
    swapDevices = lib.mkImageMediaOverride [ ];
    boot.initrd.luks.devices = lib.mkImageMediaOverride { };

    fileSystems = lib.mkImageMediaOverride (
      config.lib.isoFileSystems or {
        "/" = {
          fsType = "tmpfs";
          options = [ "mode=0755" ];
        };
      }
    );

    isoImage.makeEfiBootable = true;
    isoImage.makeUsbBootable = true;
  };

  i18n.defaultLocale = "${vars.defaultLocale}";

  i18n.extraLocales = [
    "C.UTF-8/UTF-8"
    "en_US.UTF-8/UTF-8"
  ];
  i18n.supportedLocales = [
    "C.UTF-8/UTF-8"
    "en_US.UTF-8/UTF-8"
    "pl_PL.UTF-8/UTF-8"
  ];

  i18n.extraLocaleSettings = {
    LC_ALL = "${vars.defaultLocale}";
  };
  services.xserver.xkb = {
    layout = "pl,us";
    variant = "";
  };

  #security.polkit.enable = true;
  nix = {
    package = pkgs.lixPackageSets.latest.lix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };
  };

  nixpkgs = {
    config = {
      allowUnfree = true; # Allow unfree packages
    };
    overlays = [
      inputs.nix-vscode-extensions.overlays.default
      (final: prev: {
      })
    ];
  };

  system.stateVersion = "26.05";

}
