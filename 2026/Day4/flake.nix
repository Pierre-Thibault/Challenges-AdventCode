{
  description = "Advent of Code 2026 Day 4 - Lobster development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            lobster # Compiler + VM, ships the standard modules (std, dictionary, vec...)
          ];

          # Path to the bundled standard modules, handy for reading their source
          LOBSTER_MODULES = "${pkgs.lobster}/share/Lobster/modules";

          shellHook = ''
            echo "Lobster development environment loaded!"
            echo ""
            echo "Available commands:"
            echo "  lobster main.lobster                      - Compile and run"
            echo "  lobster --runtime-stack-traces main.lobster - Run with stack traces"
            echo "  lobster --errors 10 main.lobster          - Show up to 10 compile errors"
            echo ""
            echo "Standard modules: \$LOBSTER_MODULES"
          '';
        };
      }
    );
}
