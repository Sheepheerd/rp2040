{
  description = "C development flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    bramble.url = "github:Sheepheerd/nix-bramble";
  };
  outputs =
    { self, bramble, ... }@inputs:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system: f { pkgs = import inputs.nixpkgs { inherit system; }; }
        );
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs }:
        {
          default = pkgs.mkShell.override { } {
            packages = with pkgs; [

              # Development tools
              valgrind
              clang-tools
              astyle
              cmake
              cppcheck

              gcc-arm-embedded-13
              bramble.packages.${system}.bramble
              bramble.packages.${system}.bcompile
              bramble.packages.${system}.bclean
            ];
          };
        }
      );
    };
}
