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

        python = pkgs.python311;
        nodejs = pkgs.nodejs_22; # LTS
        postgresql = pkgs.postgresql_15; # 11+ per README
        
        pythonBuildInputs = with pkgs; [
          stdenv.cc.cc
          libffi
          openssl
          postgresql
          libjpeg
          zlib
          ncurses
          libxcrypt
        ];
      in
      {
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            pkg-config
          ];

          buildInputs = with pkgs; [
            python
            nodejs
            postgresql
            redis
            git
          ] ++ pythonBuildInputs;

          shellHook = ''
            export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath pythonBuildInputs}:$LD_LIBRARY_PATH"
            export PATH="$PWD/.venv/bin:$PATH"
            
            if [ ! -d ".venv" ]; then
              ${python}/bin/python -m venv .venv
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
