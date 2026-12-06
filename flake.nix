{
  description = "My nvim configuration";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    supportedSystems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    forEachSystem = nixpkgs.lib.genAttrs supportedSystems;

    # CLI tools needed outside/independent of nvim's own LSP runtime:
    # shell utilities, native build toolchains Mason shells out to when a
    # package has no prebuilt release (treesitter parsers need a C
    # compiler; nil_ls's Mason installer runs `cargo install` from
    # source; gopls/gofumpt/goimports are installed via `go install`),
    # and stylua as a standalone formatter CLI. LSP
    # servers/formatters that Mason already tracks via ensure_installed
    # (see lua/config/lsp.lua) belong there, not here — avoids two
    # managers installing the same binary under different paths.
    runtimeDeps = pkgs:
      with pkgs; [
        git
        ripgrep
        fd
        gcc
        gnumake
        cargo
        rustc
        go
        nodejs_22
        stylua
        # Typst CLI: tinymist's `tinymist.exportPdf` shells out to this
        # (live browser preview via `tinymist.preview` needs no CLI).
        typst
      ];

    homeModule = {
      config,
      lib,
      pkgs,
      ...
    }: let
      cfg = config.programs.nvim-cglavin;
    in {
      options.programs.nvim-cglavin = {
        enable =
          lib.mkEnableOption "cglavin's neovim configuration"
          // {default = true;};
        configPath = lib.mkOption {
          type = lib.types.path;
          default = "${config.home.homeDirectory}/coding/nvim";
          description = ''
            Path to the writable git checkout of this repo (NOT a nix store
            path). vim.pack.add() writes nvim-pack-lock.json and clones
            plugins directly into stdpath('config'), so ~/.config/nvim is
            symlinked straight to this checkout rather than copied from the
            store.
          '';
        };
      };

      config = lib.mkIf cfg.enable {
        programs.neovim = {
          enable = true;
          defaultEditor = true;
          viAlias = true;
          vimAlias = true;
          vimdiffAlias = true;

          # home-manager's neovim module otherwise wants to own
          # ~/.config/nvim/init.lua itself (for provider/wrapper lua),
          # which collides with the whole-directory symlink below.
          # sideloadInitLua injects that lua via a wrapper flag instead
          # of writing a file, leaving init.lua entirely ours.
          sideloadInitLua = true;
        };

        home.packages = runtimeDeps pkgs;

        xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink cfg.configPath;
      };
    };
  in {
    homeModules.default = homeModule;

    devShells = forEachSystem (system: let
      pkgs = import nixpkgs {inherit system;};
    in {
      default = pkgs.mkShell {
        packages = runtimeDeps pkgs;
      };
    });
  };
}
