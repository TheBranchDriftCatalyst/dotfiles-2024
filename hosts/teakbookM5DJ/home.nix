# Livery for teakbookM5DJ.
# (Devspace root and org layout are machine-agnostic now — ~/devspace with
# per-org subdirs, defaults in home/catalyst.nix; identity per org dir in
# home/contexts.nix. Nothing devspace-flavored left to override here.)
_:

{
  # mise — HOST-SCOPED on purpose. Only the work machine needs it: work repos
  # pin runtimes with .nvmrc / .python-version and must not be asked to adopt
  # nix. Personal machines stay nix-only; see the header in mise.nix.
  #
  # saml2aws — HOST-SCOPED for the same reason: only this machine talks to
  # AWS via Okta SAML (DJ Daniels' work accounts); see the header in
  # saml2aws.nix.
  imports = [
    ../../home/mise.nix
    ../../home/saml2aws.nix
  ];

  # values live in palette.nix (plain attrset) so rice.nix — a darwin-layer
  # module that can't see HM config — colors the bar/borders from the same file
  catalyst.palette = import ./palette.nix;

  # This is the machine catalyst-cli is developed on: run the working copy
  # (on dev), not a pinned build, so a fix is usable the moment `task build`
  # finishes. "dev" or "main" go back to a flake-pinned build of that branch
  # (see home/catalyst.nix).
  catalyst.devspace.track = "local";

  # wakatime: the label this box reports to the receiver. Per-host on purpose
  # — it is the only field in home/wakatime.nix that differs by machine, and
  # the receiver's dashboard has no other way to tell the two Macs apart.
  # Free-form: rename it and the receiver follows on the next heartbeat (old
  # heartbeats keep the old name in history).
  catalyst.wakatime.machineName = "teakbook-work";

  # hermes talks to the ollama on catalystM5 — this machine holds no weights.
  # mDNS name, not an IP: both Macs move between networks, and a DHCP lease is
  # not a stable address. Requires catalystM5 awake and on the same network;
  # hermes fails per-request when it is not, which is the honest behaviour
  # (nothing here can conjure a 25GB model onto the work laptop).
  catalyst.hermes.ollamaUrl = "http://catalystM5.local:11434/v1";
}
