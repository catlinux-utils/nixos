{
  config,
  lib,
  pkgs,
  vars,
  ...
}:

{
  users.users.${vars.user} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "gamemode"
      "wideo"
      "render"
      "docker"
      "podman"
      "libvirtd"
    ];
    shell = pkgs.zsh;
    initialPassword = "${vars.initialPassword}";
  };
}
