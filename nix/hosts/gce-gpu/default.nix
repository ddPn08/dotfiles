{
  nixpkgs,
  home-manager,
  neovim-nightly-overlay,
  tuicr,
  pi,
}:
let
  lib = nixpkgs.lib;
  system = "x86_64-linux";
  username = "ddpn08";
  home-dir = "/home/${username}";
in
lib.nixosSystem {
  inherit system;
  modules = [
    "${nixpkgs}/nixos/modules/virtualisation/google-compute-config.nix"
    ../../nixos/config/i18n.nix
    ../../nixos/config/nix.nix
    (import ../../nixos/config/programs.nix {
      inherit lib;
      pkgs = nixpkgs.legacyPackages.${system};
    })
    home-manager.nixosModules.home-manager
    ({ config, pkgs, ... }: {
      system.stateVersion = "26.05";
      nixpkgs.config.allowUnfree = true;
      nix.settings.trusted-users = [ username ];

      boot.initrd.availableKernelModules = [ "nvme" ];
      boot.loader.timeout = lib.mkForce 5;
      boot.loader.grub = {
        enable = true;
        device = lib.mkForce "nodev";
        efiSupport = true;
        efiInstallAsRemovable = true;
        configurationLimit = lib.mkForce 5;
      };
      fileSystems."/boot" = {
        device = "/dev/disk/by-label/ESP";
        fsType = "vfat";
      };

      networking.hostName = "mitsuhori-workspace";
      networking.useDHCP = false;
      networking.interfaces.eth0.useDHCP = true;
      networking.firewall.enable = true;
      networking.firewall.interfaces.eth0.allowedTCPPorts = [ 22 ];
      # This VM uses instance metadata SSH keys rather than Google OS Login.
      security.googleOsLogin.enable = lib.mkForce false;
      services.openssh.openFirewall = false;
      services.openssh.settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
      users.users.${username} = {
        isNormalUser = true;
        linger = true;
        extraGroups = [
          "wheel"
          "docker"
        ];
        shell = pkgs.zsh;
      };

      hardware.graphics.enable = true;
      services.xserver.videoDrivers = [ "nvidia" ];
      hardware.nvidia = {
        open = true;
        nvidiaSettings = false;
      };
      hardware.nvidia-container-toolkit.enable = true;

      environment.etc."nvidia-container-runtime/config.toml".text = ''
        disable-require = true
        supported-driver-capabilities = "compat32,compute,display,graphics,ngx,utility,video"
        [nvidia-container-cli]
        environment = []
        ldconfig = "@${lib.getExe' pkgs.glibc "ldconfig"}"
        load-kmods = true
        no-cgroups = false
        path = "${lib.getExe' pkgs.libnvidia-container "nvidia-container-cli"}"
        [nvidia-container-runtime]
        mode = "cdi"
        runtimes = ["docker-runc", "runc", "crun"]
        [nvidia-container-runtime-hook]
        path = "${lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package}/bin/nvidia-container-runtime-hook"
        skip-mode-detection = false
        [nvidia-ctk]
        path = "${lib.getExe' config.hardware.nvidia-container-toolkit.package "nvidia-ctk"}"
      '';

      virtualisation.docker = {
        enable = true;
        daemon.settings = {
          default-runtime = "nvidia";
          runtimes.nvidia = {
            path = "${lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package}/bin/nvidia-container-runtime";
            args = [ ];
          };
        };
        extraPackages = [
          (lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package)
        ];
      };

      time.timeZone = "Asia/Tokyo";

      home-manager.useUserPackages = true;
      home-manager.users.${username} =
        { config, ... }:
        import ../../home-manager {
          enableDockerCredentialHelpers = false;
          inherit
            config
            lib
            system
            username
            home-dir
            nixpkgs
            neovim-nightly-overlay
            tuicr
            pi
            ;
        };
    })
  ];
}
