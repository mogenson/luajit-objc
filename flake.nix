{
  description = "Objective-C runtime bridge for LuaJIT on arm64 macOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.luajit.pkgs.buildLuaPackage {
            pname = "luajit-objc";
            version = "0.1.0";
            src = self;
            dontBuild = true;
            installPhase = ''
              runHook preInstall
              install -Dm644 objc.lua $out/share/lua/${pkgs.luajit.luaversion}/objc.lua
              runHook postInstall
            '';
          };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          lua = pkgs.luajit.withPackages (p: [
            p.busted
          ]);
        in
        {
          default = pkgs.mkShell {
            packages = [
              lua
              pkgs.lua-language-server
            ];
          };
        }
      );
    };
}
