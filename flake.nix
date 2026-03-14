{
  description = "AutoRecon";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      python = pkgs.python312;

      impacket-old = python.pkgs.impacket.overridePythonAttrs (old: rec {
        version = "0.10.0";

        src = pkgs.fetchPypi {
          pname = "impacket";
          inherit version;
          hash = "sha256-uOsCCiy7RxRmac/jHGS7Ln1kmdBJxJPWQYuXFvXHRYM=";
        };
        propagatedBuildInputs = with python.pkgs; [
          future
          chardet
        ];
      });

      psutil-old = python.pkgs.psutil.overridePythonAttrs (old: rec {
        version = "5.9.8";

        src = pkgs.fetchPypi {
          pname = "psutil";
          inherit version;
          hash = "sha256-a+Em4yJUht/yhqj7mgYkalJT9MfFO0depfWsk05kGUw=";
        };
      });
    in
    {
      packages.${system}.default = python.pkgs.buildPythonApplication rec {
        pname = "autorecon";
        version = "2.0.36";

        pyproject = true;

        src = pkgs.fetchFromGitHub {
          owner = "AutoRecon";
          repo = "AutoRecon";
          rev = "master";
          hash = "sha256-xSRfsfLRYt7jS5Jpp6fz5/Kj2DiNI3hgUbUI9w3AHkw=";
        };

        build-system = with python.pkgs; [
          poetry-core
        ];

        dependencies = with python.pkgs; [
          appdirs
          colorama
          requests
          rich
          toml
          unidecode
          platformdirs
          impacket-old
          psutil-old
        ];

        doCheck = false;

        meta = with pkgs.lib; {
          description = "Multi-threaded network reconnaissance tool";
          homepage = "https://github.com/AutoRecon/AutoRecon";
          license = licenses.gpl3Only;
          mainProgram = "autorecon";
          platforms = platforms.all;
        };
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/autorecon";
      };
    };
}
