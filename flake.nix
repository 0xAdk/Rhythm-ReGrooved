{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    self.submodules = true;
  };

  outputs = inputs:
    inputs.flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import inputs.nixpkgs {inherit system;};
      build = import ./sys/nix pkgs;
    in rec {
      formatter = pkgs.alejandra;

      packages.switch-tools = pkgs.callPackage ./nix/switch-tools/package.nix {};

      devShells.default = let
        stdenv = pkgs.overrideCC pkgs.stdenv (pkgs.llvmPackages.libcxxClang.overrideAttrs (prev: {
          postFixup =
            prev.postFixup
            + ''
              echo "export NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING=1" >> $out/nix-support/setup-hook
            '';
        }));
      in
        pkgs.mkShell.override {inherit stdenv;} {
          buildInputs = build.dependencies ++ [pkgs.inetutils];
          SWITCHTOOLS = "${packages.switch-tools}/bin";
        };
    });
}
