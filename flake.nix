{
  description = "Minimal package definition for aarch64-darwin";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/nixos-wsl";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-vscode-server.url = "github:nix-community/nixos-vscode-server";

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tuicr = {
      url = "github:agavra/tuicr";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pi = {
      url = "github:earendil-works/pi/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      nixos-wsl,
      nixos-vscode-server,
      neovim-nightly-overlay,
      tuicr,
      pi,
      ...
    }:
    {
      darwinConfigurations = (
        import ./nix/hosts/mba {
          inherit
            self
            nixpkgs
            nix-darwin
            home-manager
            neovim-nightly-overlay
            tuicr
            pi
            ;
        }
      );
      nixosConfigurations = {
        gce-gpu = import ./nix/hosts/gce-gpu {
          inherit
            nixpkgs
            home-manager
            neovim-nightly-overlay
            tuicr
            pi
            ;
        };
        pve01-workspace = import ./nix/hosts/pve01-workspace {
          inherit
            nixpkgs
            home-manager
            nixos-vscode-server
            neovim-nightly-overlay
            tuicr
            pi
            ;
        };
        wsl = import ./nix/hosts/wsl {
          inherit
            nixpkgs
            nixos-wsl
            home-manager
            neovim-nightly-overlay
            tuicr
            pi
            ;
        };
      };
      homeConfigurations =
        import ./nix/hosts/portable {
          inherit
            nixpkgs
            home-manager
            neovim-nightly-overlay
            tuicr
            pi
            ;
        };
    };
}
