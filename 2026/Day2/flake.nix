{
  description = "Advent of Code 2026 Day 2 - V development environment";

  inputs = {
    # Pinned to 26.05 on purpose: its vlang 0.5 is the version v-analyzer builds with.
    # nixos-unstable ships vlang 0.5.2, which no v-analyzer commit builds with.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # v-analyzer (V language server) is not packaged in nixpkgs: build it from source
        v-analyzer = pkgs.stdenv.mkDerivation rec {
          pname = "v-analyzer";
          # Tag 0.0.6 is too old for V 0.5, and master (2026-11+) needs a newer V.
          # This commit builds with vlang 0.5 (nixos-26.05).
          version = "0.0.6-unstable-2026-06-20";

          src = pkgs.fetchFromGitHub {
            owner = "vlang";
            repo = "v-analyzer";
            rev = "925d4570d1668746762a2cdf0ecb9a25be704a67";
            fetchSubmodules = true; # tree-sitter core bindings
            hash = "sha256-+9+V9iyROiz8fcmFTnoxpfTUAnfEgUiLosH1YUS0lK4=";
          };

          # V 0.5 panics on some syntax errors with `-check`, leaving Helix without
          # diagnostics: retry with `-check-syntax` in that case.
          patches = [ ./v-analyzer-panic-fallback.patch ];

          nativeBuildInputs = [
            pkgs.vlang
            pkgs.makeWrapper
          ];

          buildPhase = ''
            runHook preBuild
            # V needs a writable home for its cache and modules
            export HOME=$TMPDIR
            export VMODULES=$TMPDIR/.vmodules
            v . -o v-analyzer -prod -no-parallel
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm755 v-analyzer $out/bin/v-analyzer
            # v-analyzer looks for a dir holding both `v` and `vlib/`; in nixpkgs
            # that is $vlang/lib, which it can't guess. Without it, no diagnostics.
            wrapProgram $out/bin/v-analyzer \
              --set-default VROOT ${pkgs.vlang}/lib
            runHook postInstall
          '';
        };
      in
      {
        packages.v-analyzer = v-analyzer;

        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.vlang # Compiler, also provides `v fmt`, `v test`, `v vet`
            v-analyzer # Language server expected by Helix
          ];

          # Name the C compiler explicitly: with `cc`, V detects gcc by parsing
          # `cc --version` in English, which fails under a non-English locale
          # ("Compilation with unknown C compiler").
          VFLAGS = "-cc gcc";

          shellHook = ''
            # V writes its cache under $HOME/.vmodules by default
            export VMODULES=''${VMODULES:-$HOME/.vmodules}

            echo "V development environment loaded!"
            echo ""
            echo "Available commands:"
            echo "  v run main.v          - Build and run a file"
            echo "  v -g main.v           - Build with debug info"
            echo "  v test .              - Run tests (*_test.v)"
            echo "  v fmt -w <file>       - Format V code"
            echo "  v vet <file>          - Lint V code"
            echo "  v-analyzer            - V Language Server (used by Helix)"
            echo ""
            echo "$(v version)"
          '';
        };
      }
    );
}
