# saml2aws config — ~/.saml2aws, materialized from 1Password on every switch.
#
# HOST-SCOPED on purpose, same reasoning as mise.nix: only the work machine
# (hosts/teakbookM5DJ) talks to AWS via Okta SAML. This module is generic —
# not imported from home/default.nix — so a host opts in explicitly.
#
# ── why the WHOLE file, not op:// field templating ──────────────────────────
# Same call as home/kube.nix, for the same reason: ~/.saml2aws holds 8 account
# sections (dev/qa/sandbox/prod/data/shared/logs/security) that change as a
# unit when an account is added, renamed, or rotated. Templating each field
# would mean editing nix every time; as a document, adding an account is a
# 1Password edit and a switch. The real username lives ONLY in 1Password and
# in $HOME — never in this repo, not even as a placeholder.
#
# ── setup (one time) ────────────────────────────────────────────────────────
# Write the real ~/.saml2aws by hand (real username, all account sections),
# then:
#   just saml2aws-config-push
# Rotate/extend by editing ~/.saml2aws locally and re-running that recipe, or
# editing the document in 1Password directly and `just saml2aws-config-pull`.
#
# Degrades exactly like kubeconfig: if op is locked, absent, or offline, an
# existing ~/.saml2aws is LEFT ALONE and activation continues.
{
  pkgs,
  lib,
  config,
  ...
}:

let
  target = "${config.home.homeDirectory}/.saml2aws";
  # 1Password Document item — NOT an op:// field reference, same reason as
  # kube.nix: a document's payload is not a field, so `op read` cannot fetch
  # it; `op document get` is the right tool.
  opVault = "dev";
  opItem = "saml2aws-config";
  # Explicit on purpose: a SECOND 1Password account (helloteak.1password.com,
  # which the login wrapper below needs for the Okta item) is also signed in
  # on this machine, and that account cannot see vault `dev` at all — op's
  # ambient-default-account resolution silently picks the wrong one once
  # more than one account is signed in, so every call here pins the account.
  opAccount = "my.1password.com";
in
{
  home.activation.saml2awsConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    _out=${lib.escapeShellArg target}
    _op="${pkgs._1password-cli}/bin/op"

    _tmp=$(mktemp)
    if "$_op" document get ${lib.escapeShellArg opItem} \
         --vault ${lib.escapeShellArg opVault} --account ${lib.escapeShellArg opAccount} \
         --out-file "$_tmp" --force >/dev/null 2>&1; then
      if [ -s "$_tmp" ]; then
        $DRY_RUN_CMD install -m 600 "$_tmp" "$_out"
        echo "saml2aws: ~/.saml2aws materialized from 1Password"
      else
        echo "saml2aws: ✖ 1Password returned an empty document — keeping existing config"
      fi
    else
      if [ -e "$_out" ]; then
        echo "saml2aws: ✖ op document get failed (locked? offline?) — keeping existing ~/.saml2aws"
      else
        echo "saml2aws: ✖ op document get failed and no existing config — saml2aws has no accounts."
        echo "saml2aws:   unlock 1Password and re-run, or seed once with:"
        echo "saml2aws:     op document create ~/.saml2aws --title saml2aws-config --vault dev --account my.1password.com"
      fi
    fi
    rm -f "$_tmp"
  '';

  # Login wrapper: Okta password from 1Password, so only the push-MFA
  # approval on the phone is left to do by hand.
  #
  # The password lives in a DIFFERENT 1Password account than every other
  # secret in this repo (those are all in the personal account's `dev`
  # vault) — this one is the work account, vault `Employee`, item `Okta` —
  # hence the explicit --account below. Field label is oddly
  # "confirmPassword" despite being the login password (purpose: PASSWORD);
  # if that ever stops resolving, the field's internal id is `password`
  # (op://Employee/Okta/password).
  programs.zsh.initContent = lib.mkAfter ''
    aws-saml-login() {
      local account="''${1:?usage: aws-saml-login <dev|qa|sandbox|prod|data|shared|logs|security>}"
      # --idp-account, NOT --profile: that picks the [section] in
      # ~/.saml2aws (defaults to "default", which does not exist here --
      # fails as "URL empty in idp account"). --profile is a DIFFERENT
      # flag that only overrides which AWS CLI profile the resulting
      # credentials get written to; leaving it unset means each account's
      # own aws_profile= in ~/.saml2aws wins, which is what we want.
      SAML2AWS_PASSWORD="$(op read 'op://Employee/Okta/confirmPassword' --account helloteak.1password.com)" \
        saml2aws login --idp-account "$account" --skip-prompt --force
    }
  '';
}
