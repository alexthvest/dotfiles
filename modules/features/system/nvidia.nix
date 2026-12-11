{
  flake.modules.nixos.nvidia = {
    hardware = {
      graphics.enable = true;
      nvidia = {
        open = true;
        modesetting.enable = true;
      };
    };

    services.xserver.videoDrivers = [ "nvidia" ];

    nixpkgs.config.allowUnfreePackages = [
      "nvidia-settings"
      "nvidia-x11"
    ];
  };
}
