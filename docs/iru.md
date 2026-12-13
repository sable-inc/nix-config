# Trial and new-hire Macs in Iru (v2)

Setting up a Mac? Follow `docs/new-mac-runbook.md` step by step. Before anyone continues
Setup Assistant, do "ADE preflight (required before anyone continues Setup Assistant)" below.
This doc is the background.

Iru runs the install that `docs/claude-setup-v1.md` does by hand, for trial Macs and for
new-hire Macs. With Ethernet, Setup Assistant shows no screens; on Wi-Fi it asks only for
language, country and Wi-Fi. Iru creates the `sable` admin account, then installs the Command Line Tools, Nix and this repo with the trial
or onboard profile, and reports `sable-doctor` daily. A new hire's own sign-ins (GitHub, Google, Claude) need
their password and phone, so they stay with that person, guided by the Claude prompt. Trial Macs keep the
slot's Chrome, Claude Code, Codex, Cursor, Claude app, ChatGPT, Slack and 1Password sign-ins across trials
(trial-tools `mac-cleanup` KEEP_LOGIN). On a DS slot it also keeps `~/.config/sable/credentials.json`
(the slot's own `sable login`). Never copy that file from another machine. GitHub auth is deleted with the other tokens, and `sable-setup` signs
the slot back in.

| blueprint | for | bootstrap profile |
|:--|:--|:--|
| **Sable Onboard** | new hires | `onboard` |
| **Sable Trial** | trial laptops | `trial` |
| **Default Blueprint** | every other Mac: those enrolled before Nov 2026, and new hires after their first week | none (security settings; plus the Chrome extensions profile, assigned before any hire moves) |

Automated Device Enrollment is connected (Apple Business, Oct 29, 2026): a Mac that is in
Apple Business enrolls into Iru during Setup Assistant. A Mac not already in Apple Business
can be added with Apple Configurator for iPhone (see the end of this doc) or enrolled by hand.

## One-time setup in the Iru console

Sable Onboard and Sable Trial each get these items (done Nov 5, 2026):

| library item | setting | file |
|:--|:--|:--|
| Device Name | name and hostname `sable-` + Asset tag | |
| Custom Profile | upload; installs the SableBrowse and 1Password Chrome extensions. Also on Default Blueprint (before a hire moves). Does not disable Chrome sync | `mdm/chrome-sablebrowse.mobileconfig` |
| Custom Profile "Sable: Chrome sync off" | Sable Trial only. `SyncDisabled` so a trialer's history and bookmarks cannot return after cleanup; Chrome stays signed in. Not on Sable Onboard or Default Blueprint | `mdm/chrome-trial-sync.mobileconfig` |
| Custom Profile "Sable: Computer use (Orca, Claude, ChatGPT)" | Sable Trial and Sable Trial (idle) (added Nov 23, 2026). Not on Sable Onboard or Default Blueprint yet. Needs a supervised Mac. Lets Orca (and its `Orca Computer Use` helper), the Claude app and the ChatGPT app (and its Codex Computer Use service `com.openai.sky.CUAService` and client `com.openai.sky.CUAService.cli`) control the Mac: Accessibility, PostEvent and Automation of System Events and Finder are allowed with no prompt for all seven ids. **Screen & System Audio Recording can't be turned on by any MDM**: Apple only accepts Deny or `AllowStandardUserToSetSystemService` for ScreenCapture, and there is no MDM key for system-audio-only recording. ScreenCapture in this profile is Orca-only (`com.stablyai.orca` and `com.stablyai.orca.computer-use`, `AllowStandardUserToSetSystemService`). No Claude or ChatGPT id has a ScreenCapture entry. The person at the Mac turns on Screen & System Audio Recording for Orca and Orca Computer Use, and System Audio Recording Only for Orca, once per Mac (`docs/new-mac-runbook.md`, Part F, step 6). The light cleanup doesn't touch privacy settings, so it lasts across trials. The profile also sets `forceBypassScreenCaptureAlert` so macOS doesn't re-ask every month. Check a Mac with `mdm/iru-computer-use-check.sh` (read-only; the Iru item runs daily and only prints. Read its per-device output from the item's status in Iru, API `GET https://sable.api.iru.com/api/v1/library/library-items/<id>/status`, `log` field). It checks the designated requirement for all seven profile ids, including `com.openai.sky.CUAService` and `com.openai.sky.CUAService.cli`. If an app's developer changes its signing, the matching line stops applying: the check prints "DOES NOT MATCH" | `mdm/computer-use-pppc.mobileconfig` |
| Custom Profile "Sable: App Management (Terminal, Ghostty)" | Sable Trial and Sable Trial (idle) (added Dec 13, 2026; Iru id d8cb55f1-6d0f-4a03-b5b5-f88979650dfc). Not on Sable Onboard or Default Blueprint. Pre-grants App Management (TCC SystemPolicyAppBundles, Allow) to Terminal (com.apple.Terminal) and Ghostty (com.mitchellh.ghostty, team 24VZTF6M5V) so a hand-run build-switch can update /Applications/Nix Apps without the manual switch (docs/new-mac-runbook.md, Part F, step 7). iTerm and Cursor are not in it | mdm/app-management-pppc.mobileconfig |
| Custom Profile "Sable: Notifications" | not assigned yet. Upload before `git push origin main:fleet`. Slack and Orca notifications on (banners, sounds, badges), no prompt; also on Default Blueprint. Does not require a supervised Mac | `mdm/notifications.mobileconfig` |
| Custom Script | run once per device; paste the file with `profile` set for the blueprint | `mdm/iru-bootstrap.sh` |
| Custom Script | run daily; paste the file | `mdm/iru-doctor.sh` |
| Custom Script | run every check-in; paste the file (same for both blueprints). On a trial Mac it also runs `sable-accept-invites` as user `sable` before the rebuild | `mdm/iru-update.sh` |
| Custom Script "Sable: Vanta Device Monitor" | run once per device; paste the file with the Vanta key filled in; also on Default Blueprint | `mdm/iru-vanta.sh` |
| Automated Device Enrollment | Mac: "Skip all screens", auto-advance (needs Ethernet), primary account "Skip", provision local admin `sable`, made the MDM-enabled user. Sable Trial password: 1Password item **Trial-pw** in that slot's own vault `Trial – <slot>` (the guest does not see a shared Trial vault; no vault id is stored here). Sable Onboard password: the setup password from Sable's vault | |

The bootstrap is one library item per blueprint, because `profile` differs. The other items
are shared. To make another blueprint like these, duplicate Sable Trial in Iru, then swap its
bootstrap item for one with the right `profile`.

The DS package token is not a library item in this table. trial-tools `slot-creds` (Origin
sable-ai/trial-tools, one Iru item per slot, every 15 minutes) is its only writer. It writes the
`@sable-inc` scope from `github-trial-packages-token` into `~/.bunfig.toml` and `~/.config/.bunfig.toml`
only on a run that fetched `trial-inputs.env` itself and read `TRIAL_TYPE=ds` from it. The light cleanup
removes the token at the end of each trial, and a cached `ds` from an earlier trial never writes it back.
The old "Sable: trial packages" script (`mdm/iru-trial-packages.sh`) is gone: it trusted the cached
`~/trial-inputs.env`, so it could write the token back after a cleanup. Don't recreate it. If a
"Sable: trial packages" item ever turns up in the Iru library, unassign and delete it.

`iru-bootstrap.sh` downloads `target/aarch64-darwin/bootstrap` from `main`. To test a branch,
set `ref` in the pasted script to it, and set it back to `main` afterwards.

On a trial Mac, every check-in of `iru-update.sh` first runs `sable-accept-invites` as the
`sable` user, with that slot's own `gh` sign-in. It accepts every pending repository invite
whose owner is `sable-inc` and leaves every other owner pending. Accepting an invite does not
add a checkout: setup still clones only a DS slot's `REPOS`. The log
`/Library/Logs/sable/github-invites.log` records a UTC timestamp, the repo name, and the
permission. It never records a token or the invite JSON.
`sable-setup` runs the same step. `sable-doctor` fails while a `sable-inc` invite is still
pending, and warns when `gh` is not signed in.

`iru-update.sh` brings installed Macs to a released point of nix-config without anyone
typing build-switch. Merging to `main` changes no Mac. To release, run
`git push origin main:fleet` (a fast-forward of the `fleet` branch); within about 15 minutes
every trial and new-hire Mac with `sable` logged in rebuilds to it. At every other check-in
the script finds nothing new and exits. Release outside trial hours: a rebuild upgrades
Homebrew apps, and on trial Macs also removes Homebrew apps that nix-config doesn't list
(new-hire Macs keep them). It skips Macs whose
first install hasn't finished, and never runs at the same time as the bootstrap.

Vanta's antivirus test needs Vanta Device Monitor: Iru reports encryption and screen lock to
Vanta, but not XProtect, so a Mac with only Iru fails antivirus. `iru-vanta.sh` installs the
monitor and registers it to `<asset tag>@sable.ai`. The asset tag is the email's first
part and nothing else: never type `sable-` in the tag. On Automated Device Enrollment
(paths 1 and 2 below), Iru names the Mac `sable-` plus the tag, so a tag of `sable-xavier`
names it `sable-sable-xavier` and would register Vanta to `sable-xavier@sable.ai`. A
hand-enrolled Mac may not be renamed by Iru: set its local hostname to `sable-` plus the tag
in System Settings > General > Sharing. The bootstrap and `iru-vanta.sh` exit with an error
instead, before they write `local.nix` or register Vanta. The Vanta key goes only in the pasted Iru item (Vanta > Computers > Unmonitored >
View setup instructions > Option 3, shown as VANTA_KEY), never in this repo. A Mac that
already runs the monitor is left alone, unless the name starts with `sable-sable-`: that still fails until the asset tag is fixed. A Mac with the `sable` account but no `sable-` name
yet fails and retries, since Iru may not have renamed it. On Default Blueprint, an older Mac
without the `sable` account, a `sable-` name or the monitor is skipped (the item passes and says so); install the monitor on
those by hand, since the script can't tell whose Mac it is. To undo:
remove the item from the blueprints (Macs keep the monitor), and on a Mac run
`sudo /usr/local/vanta/vanta-cli uninstall`. Apple's XProtect is the antivirus Vanta sees; Sable doesn't license EDR.

All three blueprints carry Sable's security settings (disk encryption, screen lock, OS
updates); add the same to any new blueprint, such as **Sable Trial (non-technical)**. The
details are kept privately. Iru escrows FileVault keys, so don't store them by hand. FileVault
can show "Error" in Iru right after setup and clear by the next sync; recheck after a sync
before treating it as a problem.

Or by API: an Iru token with these write permissions lets a script create the same items.
Grant only what is listed, and add the matching read permissions:

- Blueprints: create, update, assign library item
- Library: create and update custom scripts and custom profiles
- Devices: update (asset tag, blueprint), set name, erase

New Macs in Apple Business default to Default Blueprint. Set each new Mac's blueprint in
Iru (Enrollment, the "Enroll to" column, or the device page) before it is turned on.

## ADE preflight (required before anyone continues Setup Assistant)

Do this for a new-hire Mac and a trial Mac before anyone continues Setup Assistant. On
Nov 18-19, 2026 serial M6Q7WGL00J (enrolled in Iru on Oct 9, then wiped, then added with
Apple Configurator and assigned to the Iru ADE server on **Sable Onboard**) skipped Remote
Management and asked for an Apple Account. It had fetched its cloud configuration before
that assignment existed, and it still had the earlier enrollment. Serial KJ22C4R9PM was
brand new and enrolled. The fix was an erase from Recovery Assistant, then Setup Assistant
again.

1. In Iru, the serial already shows the assignment. Look in Enrollment > Automated Device
   Enrollment, or `GET /api/v1/integrations/apple/ade/devices`. The DEP server is Iru,
   `profile_status` is `assigned`, `last_assignment_status` is `SUCCESS`, the blueprint is
   **Sable Onboard** (new hire) or **Sable Trial** (trial Mac), and the asset tag is the one
   from `docs/new-mac-runbook.md`, Part A.
2. The Mac must not have reached the Wi-Fi or network step at any time before that
   assignment. A Mac fetches its enrollment profile once, at the network step. If it might
   have connected earlier, or it has an older Iru enrollment record (a reused Mac, or one
   enrolled before), erase it first and start Setup Assistant fresh. Hold the power button
   until startup options load, choose **Options**, then **Recovery Assistant > Erase Mac**.
   Get Matthew's OK on that serial first.
3. On Wi-Fi, the sign it worked is a **Remote Management** screen for Sable, right after
   Wi-Fi. On Ethernet, Setup Assistant advances on its own and still must not ask for an
   Apple Account. If it asks for an Apple Account, stop. The fix is that erase. A restart
   does not fix it, and filling in the screens does not fix it.
4. After Remote Management, confirm in Iru that the device's last enrollment is today before
   continuing.

The enrollment item creates `sable` itself, so nobody makes an account. Someone still logs
in as `sable` once so the bootstrap can finish. First tested on trial3 (Nov 6, 2026):
enrollment, rename, FileVault and the bootstrap all passed.

If a Mac enrolled through Apple Business keeps the wrong name, rename it on the Iru website:
the device's menu > Set device name. Iru's API can't rename these Macs.

Profile-based Device Enrollment also supervises Macs on macOS 11 or later; Apple Business
is not required for supervision. For a hand-enrolled Mac, verify that Iru applies the Device
Name item. If it does not, set the local hostname to `sable-<slot>` in System Settings >
General > Sharing before retrying the bootstrap, which requires the `sable-` prefix.

## Each Mac (new or erased)

**The one rule for whoever is at the Mac (paths 1 and 2): if Setup Assistant asks you to create
an account, or asks for an Apple Account, stop.** The Mac did not enroll. Iru creates `sable`
itself, so either prompt means Setup Assistant missed Iru. Don't create the account and don't
sign in. Do the ADE preflight above, then erase (startup options, **Options**, **Recovery
Assistant > Erase Mac**, with Matthew's OK on that serial) and start again. Erasing is the
reliable fix. Setup Assistant is where Iru creates `sable` and skips the screens.

In paths 1 and 2, the asset tag sets the name. Trial: the slot (`trial1`) with **Sable Trial**, so the Mac
becomes `sable-trial1`. New hire: their @sable.ai email before the @ (`jane` for jane@sable.ai, `jdoe` for
jdoe@sable.ai) with **Sable Onboard**, so the Mac becomes `sable-jane`. Vanta registers the
Mac to `<asset tag>@sable.ai`, so the tag must be the email before the @ and must not include
`sable-` (`xavier`, never `sable-xavier`). Lowercase letters, digits and `-` only. The name shows on the login and lock screen.

### 1. Bought through Apple Business (the normal way)

Buy every Mac this way: Apple's business store or an Apple Store business team, or a reseller
linked to Sable's Apple Business account, giving Sable's Apple Customer Number (Apple Business
> Preferences > Enrollment Information). Ask a reseller whether it is linked before buying.
These Macs appear in Iru on their own.

1. In Iru, Enrollment > Automated Device Enrollment, find the serial and set the blueprint and
   asset tag. It shows "Awaiting enrollment": that is correct, Iru is waiting for the Mac
2. Plug in Ethernet and turn it on only after the ADE preflight above. An already-used Mac:
   erase it first, from Iru if it's enrolled, otherwise as the preflight says. With Ethernet,
   Setup Assistant needs nothing; on Wi-Fi, pick the language, country and network. A Remote
   Management screen appears and Iru takes over
3. At the login screen, log in as `sable` (a trial Mac: 1Password item **Trial-pw** in vault `Trial – <slot>`; a new-hire Mac: the setup password from Sable's vault) and leave it logged
   in and plugged in. The bootstrap waits for that login before its last step

### 2. Bought anywhere else (retail, such as Best Buy)

Configurator often reports errors, and Apple Business can take a while to pass the Mac to
Iru. The Mac must not get past the first Setup Assistant screens until the ADE preflight
above passes.

1. Turn the Mac on and add it with Apple Configurator on an iPhone at the first Setup
   Assistant screen (see "Adding a Mac to Apple Business" below). Configurator often shows
   errors even when it worked. Before retrying, look for the serial in business.apple.com >
   Devices > Inventory: if it's there, the Mac was added, so don't retry. Then leave the Mac
   alone
2. In Apple Business, find the serial and check its device management service is Iru (not
   "Devices Added by Apple Configurator 2"); change it to Iru if not
3. In Iru, Enrollment > Automated Device Enrollment (Sync if it isn't listed yet): wait until
   the serial is there, then set the blueprint and asset tag. It shows "Awaiting enrollment"
4. Turn the Mac on and follow path 1 from step 2. Erase it first (only with Matthew's OK on
   that serial) when the ADE preflight says to, including if it went past Select Your Country
   or Region before Iru listed it. If setup finished, System Settings > General >
   Transfer or Reset > Erase All Content and Settings. If it's still in Setup Assistant, hold
   the power button until startup options load, Options, then Recovery Assistant > Erase Mac.
   Word-for-word steps (following Apple's guide: pair, shut down, assign): `docs/new-mac-runbook.md`, Part C

### Not in Apple Business at all

Only if Configurator can't add it. This is the one case where you create `sable` yourself, and
Iru may not rename the Mac:

1. Setup Assistant: create `sable` as above and log in. Set the name to `sable-<slot>` in
   System Settings > General > Sharing
2. Enroll by hand at the Iru enrollment portal with the blueprint's code (Iru > Enrollment >
   Manual Enrollment; the code is not kept in this repo). Then set the asset tag in Iru

Then, either way:

3. Wait until the bootstrap script passes on the device page (45 to 90 minutes on a fresh Mac; the first run downloads and builds everything)
4. Trial: once the Onboarding bot has written the slot's list to `sable-inc/trial-inputs`, run
   `sable-setup` in Terminal.app and follow step 7 of `docs/claude-setup-v1.md`.
   New hire: on their first day, they sign in to their apps and run `sable-setup`
   (`docs/claude-setup-v1.md`, section C)

The bootstrap log is also on the Mac at `/var/log/sable-bootstrap.log`.

## Asset tag typed with a sable- prefix

On Automated Device Enrollment, Iru's device name is `sable-` plus the asset tag. The tag is the email before the @ (`xavier`
for xavier@sable.ai), never `sable-xavier`. On Nov 11, 2026 a tag of `sable-xavier` named the
Mac `sable-sable-xavier`, registered Vanta to `sable-xavier@sable.ai`, and wrote that hostname
into `/etc/nix-darwin/local.nix`. Later correcting the tag made every bootstrap retry fail,
because `local.nix` no longer matched the Mac.

The bootstrap and Vanta Device Monitor now stop first, before writing `local.nix` or
registering Vanta:

```
FAIL: asset tag must be the email before the @ (e.g. xavier), not sable-xavier; fix the asset tag in Iru
```

1. In Iru: Devices > the Mac > **Edit device details** > **Edit asset tag**. Type only the
   email's first part (`xavier`) and save. On Automated Device Enrollment, Iru renames the Mac
   to `sable-xavier`. On a hand-enrolled Mac it may not: set that name in System Settings >
   General > Sharing
2. Leave the Mac logged in as `sable` and plugged in. The next bootstrap or update check-in
   continues. If `local.nix` already has hostname `sable-sable-xavier` and the same profile,
   that run rewrites only the `networking.hostName` line to `sable-xavier` and goes on. It
   does this only when the saved hostname is exactly `sable-` plus the Mac's current name.
   A profile mismatch, or any other hostname, still fails with `local.nix exists with a
   different profile or hostname`. Don't edit the file for that; send Matthew the log
3. If Vanta already registered the Mac, the owner is the wrong address
   (`sable-xavier@sable.ai`). In app.vanta.com > Computers, set the owner to the real email

If the log says `local.nix has hostname sable-sable-xavier and was not rewritten` and says
the profile matches, the line is the usual assignment and the profile is already right. Then,
with the real names:

```sh
sudo perl -pi -e 's/networking.hostName = "sable-sable-xavier";/networking.hostName = "sable-xavier";/' /etc/nix-darwin/local.nix
sudo chown sable /etc/nix-darwin/local.nix
```

That command changes only that hostname line. It does not fix a different profile or a
hostname line that is not the usual assignment. Then leave the Mac logged in so the bootstrap
retries. This does not need an erase.

The bootstrap temporarily grants `sable` passwordless sudo. Normal exits and handled signals
remove the grant. If cleanup cannot run (SIGKILL or reboot), the grant stops authorizing new
sudo commands two hours after creation. Commands already running are not stopped. Rerun the
bootstrap if later steps need sudo after the grant expires.

## New hires after week one

A new hire's Mac stays on **Sable Onboard** for their first week, so anything that needs
fixing can be fixed and released. After that, move it to **Default Blueprint** (the device
page, or Enrollment). Nothing nix-config installed is erased or uninstalled: the Mac just
stops getting automatic nix-config updates, so the hire's own apps, dock and settings are
never reset automatically. Running build-switch by hand from `/etc/nix-darwin` still applies
the Sable dock and settings, so only do that on purpose.

Before moving anyone, assign the Chrome extensions profile
(`mdm/chrome-sablebrowse.mobileconfig`) to Default Blueprint. A Mac moved without it loses
SableBrowse and 1Password from Chrome. Assigning it also installs both extensions on every
other Mac on Default Blueprint, including those enrolled before Nov 2026. Company-wide
additions later go to Default Blueprint as Iru apps or profiles, which only add.

## Non-technical trials

EL, AE and Marketing trials use a normal Sable Trial Mac with no GitHub or other access in
`trial-inputs.env`. `sable-setup` signs in to GitHub only to read the list, then signs out;
they only sign in to the apps. A lighter blueprint without Nix (Iru Auto
Apps instead of the bootstrap) is possible but not built.

## Reset

In this order, and finish each step before the next:

1. Revoke the trialer's access (the bots), and delete the slot's folder in
   `sable-inc/trial-inputs`. This rotates the slot's passwords and signs out
   every session, including on the Mac. Never run it while someone is setting up or signing
   in at a trial Mac (ask whoever is at the Mac): they would have to sign in to everything again
2. Check the slot's account is on Sable's Claude team with a seat that includes Claude Code.
   Without one, `claude` asks for Pro or Max at sign-in
3. Clean the Mac, not erase it. The Onboarding bot's midnight PT routine does this
   automatically, with no per-trial go (`docs/new-mac-runbook.md`, Part H), then the
   `sable-setup` check. A full erase from Iru (returns to Setup Assistant; start again at
   step 1) is the exception, with Matthew's OK on that exact serial

## Adding a Mac to Apple Business

Macs from Apple or a linked reseller appear in Apple Business on their own and go to Iru
(the default for Macs). For a Mac bought elsewhere: erase it, then at Setup Assistant add it
with Apple Configurator on an iPhone. For 30 days after that, the person at the Mac can still
remove it from management.

Apple Business does not send Configurator-added Macs to Iru. It assigns them to "Devices Added
by Apple Configurator 2", and they skip Remote Management at Setup Assistant. In Apple Business,
open each one and change its device management service to Iru, and check that the Mac shows
in Iru's Automated Device Enrollment list. Do this before continuing Setup Assistant. If the
Mac gets past Setup Assistant without the Remote Management screen, erase it and start again.
