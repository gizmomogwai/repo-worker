{
  description = "worker - More comfort for https://android.googlesource.com/tools/repo";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.packageinfo.url = "github:gizmomogwai/packageinfo";

  outputs = { self, nixpkgs, packageinfo }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in {
      packages = forAll (pkgs: {
        default = pkgs.buildDubPackage {
          pname = "worker";
          version = self.shortRev or "dirty";
          src = ./.;
          dubLock = ./dub-lock.json;
          dubBuildFlags = [ "--config=application" ];
          # Provides the `packageinfo` binary that dub.sdl runs as
          # preGenerateCommands to generate out/generated/packageinfo/packageinfo.d
          nativeBuildInputs = [ packageinfo.packages.${pkgs.stdenv.hostPlatform.system}.default ];
          installPhase = ''
            runHook preInstall
            install -Dm755 out/main/worker -t $out/bin
            runHook postInstall
          '';
        };
      });
    };
}
