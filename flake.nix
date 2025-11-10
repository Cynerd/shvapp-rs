{
  description = "Rust implementation of headless Silicon Heaven applications";

  outputs = {
    self,
    systems,
    nixpkgs,
  }: let
    inherit (builtins) head match readFile;
    inherit (nixpkgs.lib) genAttrs;
    forSystems = genAttrs (import systems);
    withPkgs = func: forSystems (system: func self.legacyPackages.${system});

    package = {rustPlatform}:
      rustPlatform.buildRustPackage {
        pname = "shvapp-rs";
        version = head (
          match ".*\nversion[ ]*=[ ]*\"([^\"]+)\"\n.*" (readFile ./Cargo.toml)
        );

        src = ./.;
        cargoLock = {
          lockFile = ./Cargo.lock;
          outputHashes = {
            "chainpack-0.1.0" = "sha256-Kda1cVZ7xMySKVN038VVMTkQZBhqW5YjTrRuQK9VUxk=";
            "shvlog-0.1.0" = "sha256-kds55o+H9ImPujPe0SdlMXLx6e/APDImuJM/pptdOUs=";
          };
        };
        doCheck = true;

        meta = with nixpkgs.lib; {
          description = "Rust implementation of headless Silicon Heaven applications";
          homepage = "https://github.com/silicon-heaven/shvapp-rs";
          license = licenses.mit;
        };
      };
  in {
    overlays.default = final: prev: {
      shvapp-rs = final.callPackage package {};
    };

    packages = withPkgs (pkgs: {default = pkgs.shvapp-rs;});

    legacyPackages =
      forSystems (system:
        nixpkgs.legacyPackages.${system}.extend self.overlays.default);

    formatter = withPkgs (pkgs: pkgs.alejandra);
  };
}
