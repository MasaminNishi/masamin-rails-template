{
  description = "Rails template development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            ruby
            claude-code
            gh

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

          # NixOS環境用の設定
          NIX_LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
            pkgs.stdenv.cc.cc
            pkgs.openssl
            pkgs.zlib
          ];

          shellHook = ''
            # NixOS環境でのRubyの動作に必要な環境変数を設定
            export NIX_LD=${pkgs.lib.fileContents "${pkgs.stdenv.cc}/nix-support/dynamic-linker"}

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
