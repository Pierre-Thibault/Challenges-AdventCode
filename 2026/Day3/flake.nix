{
  description = "Advent of Code 2026 Day 3 - Zig development environment";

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
            zig # Compiler, build system, also provides `zig fmt` (used by Helix)
            zls # Language server expected by Helix (must match the zig version)
            lldb # Debugger, provides lldb-dap for Helix
          ];

          shellHook = ''
            echo "Zig development environment loaded!"
            echo ""
            echo "Available commands:"
            echo "  zig run main.zig      - Build and run a file"
            echo "  zig run main.zig -O ReleaseFast - Optimized run"
            echo "  zig test main.zig     - Run tests (test blocks)"
            echo "  zig fmt <file>        - Format Zig code"
            echo "  zls                   - Zig Language Server (used by Helix)"
            echo ""
            echo "Zig version: $(zig version)"
          '';
        };
      }
    );
}
