{
  description = "bvkt package sets";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    in {
      packages = nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          mkSet = name: paths: pkgs.buildEnv { inherit name paths; };
        in {
          bvkt-base = mkSet "bvkt-base" (with pkgs; [
            bat
            btop
            cmake
            eza
            fzf
            jq
            macchina
            neovim
            nodejs_24
            ripgrep
            stow
            tmux
            tree-sitter
            yq
          ]);

          bvkt-work = mkSet "bvkt-work" (with pkgs; [
            (ovftool.override { acceptBroadcomEula = true; })
            crane
            devcontainer
            glab
          ]);

          bvkt-deck = mkSet "bvkt-deck" (with pkgs; [
            gcc
            cargo
            onboard
            openjdk
            x32edit
            podman
            rpi-imager
          ]);
        });
    };
}
