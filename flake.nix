{
  description = "Rails template development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            ruby

            # Build tools
            git
            pkg-config
            gnumake
            gcc

            # Native extension dependencies
            openssl
            libyaml
            zlib
            libffi
            libxml2
            libxslt
            sqlite
          ];

          shellHook = ''
            export HOME="''${HOME:-$(eval echo ~$(whoami))}"
            export GEM_HOME="$PWD/.gem"
            export PATH="$GEM_HOME/bin:$PATH"
            export RUBY_YJIT_ENABLE=1
            echo "Ruby $(ruby --version)"
            echo "Bundler $(bundler --version)"
          '';
        };
      }
    );
}
