{
  pkgs,
  inputs,
  config,
  ...
}:

let
  ryzen-smu = config.boot.kernelPackages.ryzen-smu.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ./patches/ryzen-smu-cpuid-api.patch
    ];
  });
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # Groupings to make the configuration.nix file smaller
    ./groups/environment.nix
    ./groups/hardware.nix
    ./groups/networking.nix
    ./groups/services.nix
    ./groups/programs.nix
    ./groups/steam.nix
    ./groups/systemd.nix
    ./groups/vfio.nix
    ./groups/virtualisation.nix
  ];

  boot = {
    # Use the systemd-boot EFI boot loader.
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;

    # Use latest kernel.
    kernelPackages = pkgs.linuxPackages_latest;

    kernelPatches = [
      {
        name = "amdgpu-uma";
        patch = ./patches/amdgpu-uma.patch;
      }
    ];

    kernelModules = [ "ryzen_smu" ];

    extraModulePackages = [ ryzen-smu ];

    supportedFilesystems = [ "nfs" ];
  };

  fileSystems = {
    "/home/zweiler1/NFS" = {
      device = "192.168.0.3:/srv";
      fsType = "nfs";
      options = [
        "noauto"
        "x-systemd.automount"
        "x-systemd.mount-timeout=10"
        "x-systemd-idle-timeout=1min"
        "soft"
        "timeo=50"
        "retrans=3"
        "_netdev"
        "nofail"
        "users"
      ];
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Set your time zone.
  time.timeZone = "Europe/Vienna";

  # Select internationalisation properties.
  i18n.defaultLocale = "de_AT.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_AT.UTF-8";
    LC_IDENTIFICATION = "de_AT.UTF-8";
    LC_MEASUREMENT = "de_AT.UTF-8";
    LC_MONETARY = "de_AT.UTF-8";
    LC_NAME = "de_AT.UTF-8";
    LC_NUMERIC = "de_AT.UTF-8";
    LC_PAPER = "de_AT.UTF-8";
    LC_TELEPHONE = "de_AT.UTF-8";
    LC_TIME = "de_AT.UTF-8";
  };

  security.rtkit.enable = true;
  security.polkit.enable = true;

  # Enable Qt runtime plugin and QML module discovery
  qt.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."zweiler1" = {
    isNormalUser = true;
    description = "Marc Zweiler";
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "kvm"
    ];
    shell = pkgs.fish;
  };

  home-manager = {
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs; };
    users = {
      "zweiler1" = import ./home.nix;
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?
}
