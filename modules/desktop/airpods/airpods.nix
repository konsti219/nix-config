{
  flake.modules.nixos.base = {pkgs, ...}: let
    # H2 AirPods mic over Apple's AAP channel, so A2DP playback stays on while recording
    pipewire = pkgs.pipewire.overrideAttrs (old: {
      patches = (old.patches or []) ++ [./pipewire-aap-mic.patch];
    });
  in {
    services.pipewire.package = pipewire;
    # WirePlumber loads the bluez5 plugin from the libpipewire it links
    services.pipewire.wireplumber.package = pkgs.wireplumber.override {inherit pipewire;};
  };
}
