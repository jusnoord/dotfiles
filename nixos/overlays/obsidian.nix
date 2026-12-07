# Obsidian 1.15.1: the main process's app:// request filter reads `frame.origin`
# without checking `frame`, which is undefined for frameless requests such as the
# metadata-cache worker loading. That throws ("Cannot read properties of undefined
# (reading 'origin')"), the request never completes, and the vault is stuck on
# "Indexing vault..." forever (Kanban and anything needing the cache never loads).
#
# This patches main.js inside obsidian.asar to treat a missing frame as Obsidian's
# own origin. Note: Obsidian prefers a self-downloaded copy in
# ~/.config/obsidian/obsidian-<version>.asar, which will be unpatched.
final: prev: {
  obsidian =
    prev.lib.warnIf (prev.obsidian.version != "1.15.1") ''
      overlays/obsidian.nix patches Obsidian 1.15.1 but nixpkgs now ships ${prev.obsidian.version}.
      Check whether the indexing bug is fixed, then delete overlays/obsidian.nix and _obsidian-patch-asar.py.
    ''
      (prev.obsidian.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.python3 ];
        postInstall = (old.postInstall or "") + ''
          python3 ${./_obsidian-patch-asar.py} $out/share/obsidian/obsidian.asar
        '';
      }));
}
