{ inputs, ... }:

{
  # Luciole: native Wayland file manager from noctalia-dev.
  # Trash and remote folders need services.gvfs, enabled in programs.nix.
  imports = [ inputs.luciole.nixosModules.default ];

  programs.luciole.enable = true;

  # Default file manager: open folders in Luciole (previously fell through to VS Code).
  xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
}
