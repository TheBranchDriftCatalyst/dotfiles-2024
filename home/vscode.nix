# vscode — declared small, kept small.
#
# The app itself is a Homebrew cask (darwin/brew/dev.nix) — the copy in
# /Applications that the Dock pins and that updates itself. programs.vscode
# installs pkgs.vscode by default, which quietly put a SECOND, older VS Code
# in ~/Applications/Home Manager Apps; `package` below is what stops that.
# This module owns two things:
#
#   1. The extension BASE LIST — snapshot of the 8 actually installed on
#      2026-09-08, per the brief: "keep this small, my vscodes get bloated
#      as fuck cause im a hungry nerd". Activation installs anything missing
#      from the list; it NEVER uninstalls, so trying extensions is free —
#      but only additions to this list survive a fresh machine. The list is
#      the diet.
#
#   2. settings.json — a LIVE link into dotfiles/vscode/, because VS Code
#      writes it from its own settings UI. It was generated from userSettings
#      for a while (9a683ca), which put it in the read-only store and made
#      every UI change fail with "Unable to write file". The live link keeps
#      that commit's real goal: a UI tweak lands as a repo diff, so nothing
#      drifts out of git — it just arrives as a diff to review instead of a
#      nix edit to rebuild.
#
#      Safe where claude.nix's settings.json was not: Claude Code replaces its
#      file by temp-file-then-rename, which kills a symlink. VS Code's disk
#      provider refuses atomic writes when the target is a symlink and writes
#      in place instead, so the link survives every save.
{
  config,
  lib,
  pkgs,
  dotfilesRepo,
  ...
}:

let
  repo = "${config.home.homeDirectory}/${dotfilesRepo}";
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  settingsPath =
    if isDarwin then
      "Library/Application Support/Code/User/settings.json"
    else
      ".config/Code/User/settings.json";
in
{
  home.file.${settingsPath}.source =
    config.lib.file.mkOutOfStoreSymlink "${repo}/dotfiles/vscode/settings.json";

  programs.vscode = {
    enable = true;

    # Darwin: no pkgs.vscode — Homebrew owns the app. The module still needs
    # *a* `code` for one job: when the extension list below changes it deletes
    # extensions.json and runs `code --list-extensions`, so VS Code re-indexes
    # the dir and picks up the new links. `package = null` would skip that
    # step, so hand it the cask's own CLI instead. Exits 0 when the app is
    # missing (fresh machine, brew not done yet) so it can't fail a switch.
    # Linux keeps the nixpkgs build: no cask there, so it is the only copy.
    package = lib.mkIf isDarwin (
      pkgs.writeShellScriptBin "code" ''
        app="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
        if [ ! -x "$app" ]; then
          echo "code: Homebrew VS Code not installed (darwin/brew/dev.nix)" >&2
          exit 0
        fi
        exec "$app" "$@"
      ''
    );

    # Allow manual extension installs for experimentation; only the list below
    # survives a fresh machine rebuild
    mutableExtensionsDir = true;

    profiles.default = {
      # Access marketplace via the overlay added in flake.nix
      extensions = with pkgs.vscode-marketplace; [
        anthropic.claude-code
        golang.go
        jnoortheen.nix-ide
        bbenoist.nix
        ms-vscode.makefile-tools
        max-ss.cyberpunk
        robbowen.synthwave-vscode
        ekelley.midnight-synth
        akamud.vscode-theme-onedark
        miguelsolorio.fluent-icons
        vscode-icons-team.vscode-icons
      ];
      # No userSettings: settings.json is the live link above (see header).
    };
  };
}
