{pkgs, ...}: {
  imports = [
    ../../common.nix
  ];

  scarisey.myshell.enable = true;
  scarisey.gui.enable = true;
  scarisey.gui.obs = true;
  scarisey.devtools.enable = true;
  scarisey.devtools.all = true;
  scarisey.devtools.opencode = true;
  scarisey.restic = {
    enable = true;
    cronos = true;
  };
  scarisey.kde.enable = true;

  home.packages = with pkgs; [
    herdr-desktop
    tuios
    darktable
    filter-nef-by-rating
    proton-vpn
    jellyfin-desktop
  ];
}
