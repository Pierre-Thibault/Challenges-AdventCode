{
  description = "Advent of Code 2025 Day 12 - Racket development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # Racket compiler and runtime
            racket

            # DrRacket IDE
            (racket.override { disableDocs = false; })

            # Formatter (raco fmt)
            # Note: fmt is included in racket package via raco

            # Additional development tools
            racket-minimal  # Lightweight version for CLI
          ];

          shellHook = ''
            echo "Racket development environment loaded!"
            echo ""
            echo "Available commands:"
            echo "  racket        - Run Racket REPL or execute scripts"
            echo "  drracket      - Launch DrRacket IDE"
            echo "  raco          - Racket command-line tools"
            echo "  raco fmt      - Format Racket code"
            echo "  raco test     - Run tests"
            echo ""
            echo "Racket version: $(racket --version)"

            # Install fmt package if not already installed
            if ! raco pkg show fmt &> /dev/null; then
              echo ""
              echo "Installing fmt package for code formatting..."
              raco pkg install --auto fmt
            fi

            # Install review package for linting if not already installed
            if ! raco pkg show review &> /dev/null; then
              echo ""
              echo "Installing review package for linting..."
              raco pkg install --auto review
            fi
          '';
        };

        # Optional: Add a package for building your solution
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "aoc-day12";
          version = "0.1.0";
          src = ./.;

          buildInputs = [ pkgs.racket ];

          buildPhase = ''
            # Compile Racket files if needed
            raco make *.rkt || true
          '';

          installPhase = ''
            mkdir -p $out/bin
            # Copy compiled files
            cp -r . $out/
          '';
        };
      }
    );
}
