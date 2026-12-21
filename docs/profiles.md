# Sable machine profiles

| profile | who | what changes vs `default` |
|:--|:--|:--|
| `default` | existing machines | nothing (builds the same system as `main`); Orca (orca.dev) is installed on every profile |
| `onboard` | new hire Mac (first week; then Default Blueprint in Iru, see `docs/iru.md`) | Homebrew apps the hire installs are kept (trial Macs remove them); + Notion, 1Password, Granola, Linear, Loom casks; Devin Desktop (`devin-desktop` cask, self-updating; onboard only, not on `default` or `trial`); + `sable-setup`, `sable-doctor`; the Mac's name on the login and lock screen; work-app dock (Chrome, Slack, Orca, Cursor (Grok Build.app), ChatGPT, Claude, Terminal, Wispr Flow, Zoom, Granola, Notion, Linear, Loom, 1Password, Notes, Spotify, System Settings); npm/bun globals under `$HOME`; `NPM_TOKEN` from `gh auth token` |
| `trial` | trial laptops | the same as `onboard`, except Figma and Canva instead of Loom (casks and dock); − Devin, opam, qemu, texliveFull, zig; + 1Password CLI; OpenAI and Anthropic keys copied by `sable-setup` from the slot's 1Password "Trial API keys" into the Keychain (unless `API_KEYS="no"`) |

`tex-fmt` remains available to Neovim through the shared editor configuration.

Choose at install (on a fresh Mac, in **Terminal.app**):

```sh
nix --extra-experimental-features 'nix-command flakes' run --refresh \
  github:sable-inc/nix-config#init -- --profile trial --hostname sable-trial1
```

`--ref <branch or tag>` installs that ref instead of `main`. Ref names may contain letters,
digits, `.`, `_`, `/` and `-`, and cannot start with `-`. The profile and hostname flags write
`local.nix`:

```nix
{ ... }:
{
  sable.profile = "trial";
  networking.hostName = "sable-trial1";
}
```

Then build and switch:

```sh
cd /etc/nix-darwin && nix --extra-experimental-features 'nix-command flakes' run path:.#build-switch
```

Name trial laptops after their trial account (`trial1@` is
`sable-trial1`) so two laptops never share a hostname.

Run the Nix installer and `build-switch` from Terminal.app. On macOS 27, terminals without the
right privacy permission (Orca's terminal, for example) can't write `/etc/fstab`, and the Nix
installer fails with "Operation not permitted".

`sable-setup` finishes a trial or new-hire Mac after the install: GitHub sign-in, and on an
employee Mac the sable CLI (Sable org) and SableBrowse from that Mac's `gh auth token`. A
DS trial (`TRIAL_TYPE=ds`) installs `@sable-inc/toolbelt@^0.80.0`, `@sable-inc/e2e` and
`@sable-inc/wiki` with bun. The `read:packages` token arrives in `~/.bunfig.toml`
(mode `600`, `[install.scopes]`, `@sable-inc`) from trial-tools `slot-creds` through Iru, only on a run
that freshly fetched `TRIAL_TYPE=ds`. It does not come from the slot's GitHub login, and setup
does not clone toolbelt. Sign-in is `sable login --device` as that slot's own trial account.
Engineering and every other trial type, including idle and unknown, get no sable CLI; setup
signs it out, deletes `~/.config/sable`, and removes only the `@sable-inc` entry from
`~/.bunfig.toml` if it is already there. Other Bun settings in that file stay. Only `ds` then gets the Trials org, SableBrowse and the repos in
`trial-inputs.env`. On a trial Mac it also accepts every pending `sable-inc` repository
invite (`sable-accept-invites`); invites from any other owner stay pending. The same step
runs at each Iru check-in. It stops at each step a person must do and is safe to rerun.

`sable-doctor [--trial-dir <path>]` prints PASS/FAIL per piece (apps, CLIs, gh auth and
`read:packages`, npm registry, sable CLI and Trials org, SableBrowse and its Chrome extension,
and on trial Macs each piece of access in `~/trial-inputs.env`, plus pending `sable-inc`
repository invites). A trial with no GitHub user
in the file checks only the machine, apps and CLIs. Exit code is the number of FAILs. It never prints a secret.

On an employee Mac, `@sable-inc` packages come from GitHub Packages. The profile exports
`NPM_TOKEN="$(gh auth token)"`, and `~/.npmrc` refers to it. A DS trial does not use that
token: on a trial Mac the profile exports `NPM_TOKEN` from the `@sable-inc` bunfig scope when the slot has
one (DS, `sable-npm-token`), and bun reads that scope from every global bunfig path (`~/.bunfig.toml`,
`~/.config/.bunfig.toml`, `$XDG_CONFIG_HOME/.bunfig.toml`). Employee Macs:

```sh
gh auth refresh -s read:packages
npm config set @sable-inc:registry https://npm.pkg.github.com
npm config set '//npm.pkg.github.com/:_authToken' '${NPM_TOKEN}'
```

v1 trial setup: see `docs/claude-setup-v1.md`.
