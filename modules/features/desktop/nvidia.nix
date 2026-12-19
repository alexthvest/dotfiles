{
  flake.modules.nixos.nvidia =
    { lib, ... }:
    {
      nixpkgs.config.allowUnfreePredicate =
        package:
        builtins.elem (lib.getName package) [
          "nvidia-settings"
          "nvidia-x11"
        ];

      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.graphics.enable = true;
      hardware.nvidia = {
        branch = "stable";
        modesetting.enable = true;
        open = true;
      };
    };
}
