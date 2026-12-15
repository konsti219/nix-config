{
  description = "NixOS config flake";

  inputs = {
    # Stable 26.11 NixOS/nixpkgs
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Unstable NixOS/nixpkgs
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    # nixpkgs-unstable.url = "github:NixOS/nixpkgs/master"; # Master branch: fastest updates, least cache

    # Flake output framework
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-stable";
    };

    # Imports every file under ./modules as a flake-parts module
    import-tree.url = "github:vic/import-tree";

    # NixOS Hardware GitHub repo
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    # Home Manger GitHub repo
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    # lanzaboote (secure boot)
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    # codex 0.177.4 from master (NixOS/nixpkgs#600896); drop once in nixos-unstable
    nixpkgs-codex = {
      url = "github:NixOS/nixpkgs/f703eb9ad19fcbb93e8f4df754e84fd6f33a70be";
      flake = false;
    };

    pipemeeter = {
      url = "github:konsti219/pipemeeter";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux"];

      imports = [
        inputs.flake-parts.flakeModules.modules
        (inputs.import-tree ./modules)
      ];
    };
}
