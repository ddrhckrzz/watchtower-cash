{
  description = "WatchTower.Cash development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

        python = pkgs.python310;
        
        pythonBuildInputs = with pkgs; [
          stdenv.cc.cc
          libffi
          openssl
          postgresql
          libjpeg
          zlib
          ncurses
        ];
      in
      {
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            pkg-config
          ];

          buildInputs = with pkgs; [
            python
            nodejs-18_x
            postgresql_11
            redis
            git
          ] ++ pythonBuildInputs;

          shellHook = ''
            export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath pythonBuildInputs}:$LD_LIBRARY_PATH"
            export CFLAGS="-I${pkgs.postgresql.dev}/include -I${pkgs.libffi.dev}/include"
            export LDFLAGS="-L${pkgs.postgresql.lib}/lib -L${pkgs.libffi}/lib"
            export PATH="$PWD/.venv/bin:$PATH"
            
            if [ ! -d ".venv" ]; then
              python -m venv .venv
              source .venv/bin/activate
              pip install --upgrade pip
              pip install -r requirements.txt
            else
              source .venv/bin/activate
            fi

            echo "Development environment active."
            echo "Run server: python manage.py runserver"
            echo "Run tests:  pytest"
          '';
        };
      }
    );
}
