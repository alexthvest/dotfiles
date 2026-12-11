{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.alexthvest = {
    users.users.alexthvest = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
    };

    home-manager.users.alexthvest = {
      imports = [ homeManager.alexthvest ];
    };
  };

  flake.modules.homeManager.alexthvest = {
    imports = [
      homeManager.dotfiles
      homeManager.bash
      homeManager.foot
      homeManager.fuzzel
      homeManager.git
      homeManager.lxqt-policykit-agent
      homeManager.mako
      homeManager.firefox
    ];

    home = {
      username = "alexthvest";
      homeDirectory = "/home/alexthvest";
      stateVersion = "25.11";
    };
  };
}
