{
  flake.modules.nixos.pipewire =
    { pkgs, ... }:
    {
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
        wireplumber.enable = true;
      };

      environment.systemPackages = [ pkgs.pavucontrol ];
    };
}
