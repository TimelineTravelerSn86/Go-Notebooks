{
  description = "Go notebook environment: JupyterLab with the GoNB kernel";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          gonb = pkgs.callPackage ./gonb.nix { };

          # Formats Go cells and files; VS Code runs it (see .vscode/settings.json).
          gonbfmt = pkgs.writeScriptBin "gonbfmt"
            ("#!${pkgs.python3}/bin/python3\n" + builtins.readFile ./gonbfmt.py);

          # Declarative version of `gonb --install`: nothing is written to $HOME.
          kernelSpec = pkgs.writeTextDir "kernels/gonb/kernel.json" (builtins.toJSON {
            argv = [ (pkgs.lib.getExe gonb) "--kernel" "{connection_file}" ];
            display_name = "Go (gonb)";
            language = "go";
            interrupt_mode = "message";
          });
        in
        {
          default = pkgs.mkShell {
            packages = [
              (pkgs.python3.withPackages (ps: [ ps.jupyterlab ]))
              gonb
              gonbfmt
              pkgs.go
              pkgs.gopls # completion and inspection inside cells
              pkgs.gotools # goimports, which GoNB uses to add imports
              pkgs.delve # debugger for the VS Code Go extension
              pkgs.go-tools # staticcheck, ditto
            ];
            JUPYTER_PATH = "${kernelSpec}";
          };
        });
    };
}
