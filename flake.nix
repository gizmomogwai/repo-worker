{
  description = "worker - More comfort for https://android.googlesource.com/tools/repo";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.packageinfo = {
    url = "github:gizmomogwai/packageinfo";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, packageinfo }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
      tag = builtins.head (builtins.match ''.*version "([0-9.]+)".*'' (builtins.readFile ./dub.sdl));
      version = "${tag}+${self.shortRev or self.dirtyShortRev or "dirty"}";
    in {
      packages = forAll (pkgs: {
        default = pkgs.buildDubPackage {
          pname = "worker";
          inherit version;
          src = ./.;
          postPatch = ''
            sed --in-place 's/^version ".*"/version "${version}"/' dub.sdl
          '';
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
