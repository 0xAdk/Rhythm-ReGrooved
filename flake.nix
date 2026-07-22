{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    self.submodules = true;
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs {inherit system;};
      build = import ./sys/nix pkgs;
    in rec {
      formatter = pkgs.alejandra;

      packages.switch-tools = pkgs.callPackage ./nix/switch-tools/package.nix {};
      devShells.default = pkgs.mkShell.override {stdenv = pkgs.llvmPackages.libcxxStdenv;} {
        buildInputs = build.dependencies ++ [pkgs.inetutils];
        SWITCHTOOLS = "${packages.switch-tools}/bin";
      };
    });
}
