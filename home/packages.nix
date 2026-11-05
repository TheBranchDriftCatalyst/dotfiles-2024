# The portable tool layer.
#
# This single list replaces BOTH afx's 81 packages and Brewfile.core — the
# overlap that started this rewrite. Everything here works identically on
# macOS and Linux, including tmux and eza, which afx could never supply
# (tmux ships source only; eza publishes no darwin release assets).
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # ── modern CLI replacements ──────────────────────────────────────────
    # (delta → programs.git.delta in git.nix; bat → programs.bat in cli.nix —
    # configured, not just installed)
    eza
    fd
    ripgrep
    tree
    sd
    grex

    # ── data wrangling ───────────────────────────────────────────────────
    jq
    yq-go
    fx
    gron
    xan
    jless # xan = maintained xsv fork (xsv was dropped from nixpkgs)

    # ── git & code ───────────────────────────────────────────────────────
    # (lazygit moved to programs.lazygit in cli.nix)
    gh
    ghq
    git-lfs
    difftastic
    colordiff
    diff-so-fancy
    git-open
    shellcheck
    shfmt
    gitleaks # secret scanning — wired into .githooks/pre-commit
    statix
    deadnix # nix linting (anti-patterns / dead code)

    # ── shell UX ─────────────────────────────────────────────────────────
    fzy
    zoxide
    gomi

    # ── containers & k8s ─────────────────────────────────────────────────
    kubectl
    kubectx
    kubernetes-helm
    kustomize
    k3d # local dev-cluster: dev-cluster/scripts/setup.sh spawns teak-dev with it
    k9s
    stern
    kubetail
    kubeval
    kubesec
    kubectl-view-secret # ketall: dropped from nixpkgs; use `kubectl get all -A`
    lazydocker
    ctop
    dive

    # ── cloud & IaC ──────────────────────────────────────────────────────
    awscli2
    saml2aws # SAML-federated AWS login (Okta) — config: home/saml2aws.nix
    terraform-docs
    hcl2json
    conftest
    open-policy-agent

    # ── secrets ──────────────────────────────────────────────────────────
    sops
    age
    mkcert
    _1password-cli # `op` — repos consume vault secrets via use_onepassword (home/direnv/lib)

    # ── net & inspection ─────────────────────────────────────────────────
    curl
    wget
    nmap
    socat
    testssl # httpstat: build broken on py3.14/unstable; use `curl -w`

    # ── general ──────────────────────────────────────────────────────────
    coreutils
    findutils
    gnused
    gnugrep
    gawk
    moreutils
    p7zip
    pigz
    unzip
    htop
    procs
    dust
    duf
    watch
    act
    glow
    hyperfine
    just # runs the repo justfile — the post-bootstrap control panel
    nvd # generation diffs for `just diff`
    nix-output-monitor
    nh # nicer switch UX + `nh clean` GC — justfile `switch` uses it
    beads # bd — issue tracker the claude plugins + catalyst beads.dir expect
    nodejs # the ecc Claude plugin's hooks shell out to `node -e`

    # ── fonts (these do NOT need a Homebrew cask) ────────────────────────
    nerd-fonts.hack
    nerd-fonts._3270
  ];

  # DROPPED from the old afx manifest — unused, unmaintained, or superseded.
  # Recorded here so the decision is visible rather than silently lost:
  #   exa      -> eza (upstream deprecated exa)
  #   hub      -> gh
  #   ack      -> ripgrep
  #   prok, red, bow, slit, arth, cob, jsonfmt, rargs, ktop, dockfmt, gkill,
  #   changed-objects, mmv, fillin, kail, dry, air
  #     -> niche one-offs, none referenced by any config in this repo.
  #        Re-add individually if you actually miss one.
}
