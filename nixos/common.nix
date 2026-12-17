{
  lib,
  config,
  pkgs,
  inputs,
  outputs,
  overlays,
  flakeRev,
  ...
}: {
  imports =
    builtins.attrValues outputs.nixosModules
    ++ [
      inputs.sops-nix.nixosModules.sops
      inputs.homelab-nix.nixosModules.homelab
      inputs.private-modules.nixosModules.privateModules
      inputs.determinate.nixosModules.default
    ];
  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = overlays;
  nix = {
    registry = lib.mapAttrs (_: value: {flake = value;}) inputs;
    nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;
    settings = {
      experimental-features = ["nix-command" "flakes"];
      auto-optimise-store = true;
      trusted-users = ["root" "sylvain"];
    };
  };
  time = {
    hardwareClockInLocalTime = true;
    timeZone = "Europe/Paris";
  };
  i18n = {
    defaultLocale = "fr_FR.UTF-8";
  };
  console.keyMap = "fr";
  services.journald.settings = {
    Journal = {
      SystemMaxUse = "512MB";
      SystemKeepFree = "2G";
      RuntimeMaxUse = "512MB";
      RuntimeKeepFree = "2G";
    };
  };
  # handle virtual devices
  hardware.uinput.enable = true;
  users.users.sylvain = {
    shell = pkgs.zsh;
    isNormalUser = true;
    description = "sylvain";
    extraGroups = ["networkmanager" "wheel" "docker" "libvirtd" "kvm" "uinput" "video" "render"];
    openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBLgoELNv4jTtrESfowlapxA33kJ+q1eHBED7ZvBObcbMrGwclmWKgelczhjxJ6iTpbe21BrrfFkEd5u1cjXHHMU= portable"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFfzo6os2jVd/4Q0BVk9sbn3GqQeyCddzCd4ZkgDmBLY galaxyS25"
      "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEFENGeTpyFZR0RsSHeENU5yKWwe7eJQuDB4iSPLRs6pNYIFZe5RfVi+CwZGeQeGFHJ5juaysOg8qj2tOn8d/Og= titan"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII/9EwGzvoHYDgn4zg8TCtM1eV4q5wkNMi7/QIBKztHH hyperion"
    ];
  };
  environment.systemPackages = with pkgs; [
    vim
    wget
    cachix
  ];
  systemd.settings.Manager = {
    DefaultTimeoutStopSec = "30s";
  };
  programs.zsh.enable = true;
  programs.nh = {
    enable = true;
    flake = "/home/sylvain/git/github.com/scarisey/nixos-dotfiles";
  };
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      LogLevel = "VERBOSE";
    };
  };
  environment.etc."flake-revision".text = flakeRev;
  system.stateVersion = "23.05";
}
