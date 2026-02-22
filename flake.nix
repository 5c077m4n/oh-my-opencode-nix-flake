{
  description = "Nix package for oh-my-opencode";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    bun2nix.url = "github:nix-community/bun2nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      bun2nix,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forEachSystem = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          builder = bun2nix.packages.${system}.default;
          bun2nix-cli = bun2nix.packages.${system}.bun2nix;

          src = pkgs.fetchFromGitHub {
            owner = "code-yeongyu";
            repo = "oh-my-opencode";
            rev = "v3.7.4";
            hash = "sha256-oyMWVchamI3cvguPBqzWYAbrjxHJRxvOXQi9TaNUOfA=";
          };
          generatedBunNix = pkgs.runCommand "gen-bun-nix" {
            nativeBuildInputs = [ bun2nix-cli ];
          } "bun2nix --lock-file ${src}/bun.lock --output-file $out";
          inherit (builder) mkDerivation fetchBunDeps;
        in
        {
          default = mkDerivation {
            inherit src;
            pname = "oh-my-opencode";
            version = "3.7.4";

            bunDeps = fetchBunDeps {
              inherit src;
              bunNix = generatedBunNix;
            };

            buildPhase = ''
              bun run build
            '';

            installPhase = ''
              mkdir -p $out/bin $out/lib/oh-my-opencode
              cp -r . $out/lib/oh-my-opencode
              ln -s $out/lib/oh-my-opencode/dist/index.js $out/bin/oh-my-opencode
              chmod +x $out/bin/oh-my-opencode
            '';
          };
        }
      );
    };
}
