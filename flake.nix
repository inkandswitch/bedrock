{
  description = "Ink & Switch Subduction sync servers on DigitalOcean (bedrock, bedrock-staging, coln-sync)";

  inputs = {
    command-utils.url = "git+https://tangled.org/expede.wtf/nix-command-utils";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    flake-utils.url = "github:numtide/flake-utils";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    subduction.url = "github:inkandswitch/subduction";
    subduction.inputs.nixpkgs.follows = "nixpkgs";

    # Production is pinned to subduction_cli 0.21.0, the last release bedrock
    # ran before the kh-e2e upgrade broke client connections.  It builds
    # against the nixos-26.05 nixpkgs it originally shipped with: 0.21's
    # aws-lc-sys does not build with nixos-26.11.  Drop both pins once a
    # newer release is verified on bedrock-staging.
    subduction-prod.url = "github:inkandswitch/subduction/fe481c35d9a79e2d6dca1ea4d68b2a0b35213fa2";
    subduction-prod.inputs.nixpkgs.follows = "subduction-prod-nixpkgs";
    subduction-prod-nixpkgs.url = "github:NixOS/nixpkgs/08d3a97586f6b6343b3b5e799980773629432610";

    # Pre-release Subduction for the staging droplet: the Keyhive integration
    # branch (keyhive#417).  Repoint the ref (or drop this input and use
    # `subduction`) once the branch lands on main.
    subduction-staging.url = "github:inkandswitch/subduction/kh-e2e";
    subduction-staging.inputs.nixpkgs.follows = "nixpkgs";

    unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = {
    self,
    command-utils,
    disko,
    flake-utils,
    home-manager,
    nixpkgs,
    subduction,
    subduction-prod,
    subduction-staging,
    unstable,
    ...
  }: let
    targetSystem = "x86_64-linux";

    # One entry per droplet.  The attribute name is both the NixOS hostname
    # and the flake attribute (`nixos-rebuild --flake .#<name>`).  `module`
    # sets the `bedrock.*` options; `subduction` picks which Subduction flake
    # input supplies the NixOS module, binary, and on-server scripts.
    hosts = {
      bedrock         = { module = ./hosts/bedrock.nix;         subduction = subduction-prod; };
      bedrock-staging = { module = ./hosts/bedrock-staging.nix; subduction = subduction-staging; };
      coln-sync       = { module = ./hosts/coln-sync.nix;       inherit subduction; };
    };

    unstablePkgs = import unstable {
      system = targetSystem;
      config.allowUnfree = true;
    };

    mkHost = hostname: { module, subduction }:
      nixpkgs.lib.nixosSystem {
        system = targetSystem;

        specialArgs = {
          inherit hostname;
          unstable = unstablePkgs;
          # Raw flake inputs the shared modules need at eval time (the
          # on-server command menu is built from them in common.nix).
          inputs = { inherit command-utils subduction; };
        };

        modules = [
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager
          subduction.nixosModules.default

          ./modules/common.nix
          module
        ];
      };
  in {
    nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;

    # `nix flake check` builds every host's system closure.
    checks.${targetSystem} = nixpkgs.lib.mapAttrs
      (_: host: host.config.system.build.toplevel)
      self.nixosConfigurations;
  } //
  flake-utils.lib.eachDefaultSystem (system: let
    pkgs = import nixpkgs { inherit system; };
    cmd  = command-utils.cmd.${system};

    projectCommands = import ./nix/commands.nix {
      inherit pkgs system cmd;
      hostNames = builtins.attrNames hosts;
    };

    command_menu = command-utils.commands.${system} [
      { commands = projectCommands; packages = []; }
    ];
  in {
    devShells.default = pkgs.mkShell {
      name = "bedrock-shell";

      nativeBuildInputs = [
        command_menu

        pkgs.curl
        pkgs.git
        pkgs.jq
        pkgs.nixos-rebuild
        pkgs.openssh
        pkgs.ripgrep
      ];

      shellHook = ''
        export BEDROCK_ROOT="$(pwd)"
        echo "Target: ''${BEDROCK_TARGET:-bedrock}  (set BEDROCK_TARGET=bedrock-staging|coln-sync to switch)"
        menu
      '';
    };

    formatter = pkgs.nixpkgs-fmt;
  });
}
