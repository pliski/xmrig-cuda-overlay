{
  description = "XMRig CUDA plugin overlay for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      # Overlay that can be imported into other flakes
      overlays.default = import ./overlay.nix;

      # Direct package access for each system
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ self.overlays.default ];
            config.allowUnfree = true; # Required for CUDA
          };
        in
        {
          default = pkgs.xmrig-cuda;
          xmrig-cuda = pkgs.xmrig-cuda;
        }
      );

      # Development shell for building/testing
      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        {
          default = pkgs.mkShell {
            buildInputs = with pkgs; [
              nixfmt-rfc-style
              nil # Nix LSP
            ];
            shellHook = ''
              echo "XMRig CUDA Overlay Development Shell"
              echo "Run 'nix build' to test the build"
            '';
          };
        }
      );
    };
}

