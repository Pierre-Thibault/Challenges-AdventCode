{
  description = "Advent of Code 2026 Day 1 - Odin development environment";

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
            odin # Compiler
            ols # Language server (also provides odinfmt)
            lldb # Debugger, provides lldb-dap for Helix
          ];

          # Lets ols locate the core/base/vendor collections
          ODIN_ROOT = "${pkgs.odin}/share";

          shellHook = ''
            echo "Odin development environment loaded!"
            echo ""
            echo "Available commands:"
            echo "  odin run .            - Build and run the package"
            echo "  odin build . -debug   - Build with debug info (for lldb-dap)"
            echo "  odin test .           - Run tests"
            echo "  odinfmt -w <file>     - Format Odin code"
            echo "  ols                   - Odin Language Server (used by Helix)"
            echo ""
            echo "Odin version: $(odin version)"
          '';
        };
      }
    );
}
