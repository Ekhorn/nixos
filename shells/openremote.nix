{
  pkgs ? import <nixpkgs> { },
}:

let
  commit = "f2676046a1cba86d6f86a64f5b6d427b2f4dec96"; # 1.61.1
  sha256 = "sha256-Iwqi/HUUut0bmViXcTIlD00Ae7uUk1LzNUD/Xfkz8nI=";
  playwrightShell = import ./playwright.nix { inherit pkgs commit sha256; };
in
pkgs.mkShellNoCC {
  buildInputs = with pkgs; [
    protobuf
    grpc
  ];
  inputsFrom = [ playwrightShell ];
  packages = with pkgs; [
    openjdk21_headless
    nodejs_24
    corepack_24
  ];
  shellHook = ''
    ${playwrightShell.shellHook or ""}
  '';
}
