# New Mac runbook (follow word for word)

For whoever sets up a Sable Mac: a trial laptop, a new hire's laptop, or a trial laptop being
reset for the next person. Do the steps in order. Each step says what you should see; if you
see something else, stop and check "If something goes wrong" at the end.

The background (why it works this way) is in `docs/iru.md`. You don't need it to follow this.

## The three rules

1. **Never create an account on the Mac.** Iru creates the `sable` account itself. If the Mac
   asks you to create an account, or to sign in to an Apple Account, enrollment failed: stop
   and see "If something goes wrong". (The only exception is Part I, used only when Matthew
   says so)
2. **Don't continue Setup Assistant until the ADE preflight passes** (`docs/iru.md`,
   "ADE preflight (required before anyone continues Setup Assistant)"). Turning it on is fine;
   Part C even needs it on. Stop on **Select Your Country or Region** until Part D shows the
   assignment. If the Mac reached Wi-Fi before that assignment, or Iru already had an
   enrollment for it, the preflight says to erase it first. Listing the serial is not enough.
3. **Never erase a Mac without Matthew's OK** on that exact Mac (its serial number)

## What you need

- The Mac and its charger. An Ethernet cable and USB-C Ethernet adapter if you have them
  (with Ethernet, the Mac sets itself up with no clicks; without, about four clicks)
- Access to Iru (sable.iru.com) and Apple Business (business.apple.com)
- The `sable` password: the 1Password item **Trial-pw** in that slot's own vault `Trial – <slot>`
  (for example `Trial – trial1`; ask Matthew for access). The guest does not see a shared Trial vault.
  Iru creates the `sable` account with it. Never write it in a doc, Slack or a ticket, and no vault id is stored here
- Retail Macs only: an iPhone, see Part C

## Part A. Decide the name and type

| The Mac is for | Iru blueprint | Asset tag | The Mac will be called |
|:--|:--|:--|:--|
| A trial laptop | **Sable Trial** | the slot: `trial1`, `trial2`, `trial3` (or the next free number) | `sable-trial1` |
| A new hire | **Sable Onboard** | their @sable.ai email before the @: `jane` for jane@sable.ai, `jdoe` for jdoe@sable.ai | `sable-<asset tag>`: `sable-jane` |

Lowercase letters, digits and `-` only. No spaces, no capitals. The asset tag must be the
email's first part: Vanta registers the Mac to `<asset tag>@sable.ai` (the slot's email for a
trial, such as trial1@sable.ai). Never type `sable-` in the asset tag. Iru adds that itself.
`xavier` is right; `sable-xavier` is wrong, and the Mac would be named `sable-sable-xavier`.

## Part B. Where did the Mac come from?

**Bought from Apple's business store, an Apple Store business team, or a reseller linked to
Sable's Apple Business account** (we gave them Sable's Apple Customer Number): go to Part D.
It's already in Apple Business.

**Bought anywhere else (Best Buy, Amazon, a regular Apple Store purchase, someone's old Mac):**
do Part C first.

Not sure? Go to business.apple.com > Devices, search the serial number (on the box, or on the
bottom of the Mac). Found it: Part D. Not found: Part C.

## Part C. Retail Mac: add it to Apple Business with an iPhone (once per Mac)

These steps follow Apple's guide ("Add devices using Apple Configurator" in the Apple Business
User Guide).

One-time on the iPhone:

1. Install **Apple Configurator** (by Apple) from the App Store. The iPhone needs iOS 16 or
   later
2. Open it, accept the terms, and sign in with a Sable Apple Business account that is allowed
   to add devices (Matthew's is). Approve the two-factor code if asked

For each Mac:

3. Plug the Mac into power (so it doesn't sleep) and plug in Ethernet if you have it. Turn it
   on. If it shows a login screen or desktop instead of the setup screens, it was set up
   before: stop, it needs erasing first (Part H) with Matthew's OK
4. On the Mac, choose the **language**, then stop on **Select Your Country or Region**. Do not
   go past it. If you did: hold the power button until it turns off, turn it on and start
   again
5. Open Apple Configurator on the iPhone and hold it near the Mac. The Mac shows an image to
   scan. Scan it with the iPhone. (If scanning fails: click **Pair Manually** on the Mac and
   type the six-digit code the iPhone shows)
6. If asked about a network, keep the default (the iPhone shares its Wi-Fi), or skip it if
   Ethernet is plugged in
7. Wait until the iPhone says the Mac was added. Then **shut down the Mac** (click **Shut
   Down** on the Mac, or hold the power button until it turns off)
   - If the iPhone shows an error ("There was a problem with this Mac", "Enrollment timed
     out", "Unable to parse message"): don't retry yet. Check step 8 first. It usually worked
8. On business.apple.com go to **Devices > Inventory** and search the serial number (on the
   box, or under the Mac). It should be there. Open it and check which device management
   service it's assigned to. If it isn't **Iru**: **Assign Device Management** > **Iru** >
   **Continue** > **Confirm**. (If the serial isn't there at all, repeat steps 3 to 7)
9. Go to Part D. Don't turn the Mac on again until Part D is done

## Part D. Set it up in Iru (before the Mac goes past Country or Region)

1. sable.iru.com > **Enrollment** (left menu) > tab **Automated Device Enrollment** > choose
   **All**, and search the serial number
2. Not there? Click **Fetch devices**, wait a minute and search again. A Mac you just added in
   Part C can take a while; keep fetching every few minutes. Until it's listed, don't take
   the Mac past Country or Region (this is what went wrong on Nov 6)
3. Click the Mac's name (blue, first column). Its device page opens. At the top right, next
   to the name, click **Edit device details**:
   - **Edit Blueprint** > pick the blueprint from Part A > save
   - **Edit device details** again > **Edit asset tag** > type the asset tag from Part A > save
4. Back in **Enrollment** > **Automated Device Enrollment** > **All**, the Mac's row now shows
   your blueprint under **Enroll to** and your tag under **Asset tag**. Check the
   **ADE Library Item** column says "Sable: Setup Assistant (sable account, skip all screens)"
5. **Enrollment status** says **Awaiting enrollment**. That is correct: Iru is waiting for the
   Mac. It changes to **Enrolled** during Part E. Before Part E, finish the ADE preflight in
   `docs/iru.md` ("ADE preflight (required before anyone continues Setup Assistant)"). The
   blueprint and asset tag are not enough if this Mac reached Wi-Fi before the assignment, or
   Iru already has an older enrollment for the serial.

## Part E. At the Mac

1. Plug in power. Plug in Ethernet if you have it
2. Turn it on. (A Mac from Part C: if it went past Country or Region before Part D was done,
   erase it first, Part H.) An erased Mac is already on the first screen
3. With Ethernet: do nothing, it goes through every screen by itself. Skip to step 5
4. Without Ethernet, click through only these:
   - **Language:** English, click the arrow
   - **Select Your Country or Region:** United States, **Continue**
   - **Accessibility:** **Not Now** (if shown)
   - **Wi-Fi:** pick the office network, type its password, **Continue**
5. **Remote Management** appears ("Sable can automatically configure your computer"). Click
   **Continue**. This is the screen that proves it worked. If you never see it, and instead
   see "Create a Computer Account" or an Apple Account sign-in, stop: see "If something goes
   wrong"
6. Every other screen (Location Services, Screen Time, Siri, FileVault and so
   on) is skipped by Iru. If one still appears, click **Continue**, **Not Now** or
   **Set Up Later**. Never create an account. An Apple Account prompt is not one of these
   screens. Stop, as in step 5. The fix is an erase, not a restart and not filling in the
   screens (`docs/iru.md`, "ADE preflight (required before anyone continues Setup Assistant)").
7. The login screen shows the Mac's name (`sable-trial1` or `sable-jane`) and the user
   **sable**. If the name is still something like "MacBook Pro", that's fine for now; Iru
   renames it within the hour
8. Log in as **sable** with the password from 1Password item **Trial-pw** in vault `Trial – <slot>`. If a box asks for the password to
   turn on FileVault, type the same password and click **OK**
9. Leave it **logged in, plugged in, lid open** until Part F says Pass. Don't install or
   change anything. The screen locking by itself is fine. A closed lid, a dead battery or the
   login screen is not: the Mac sleeps or waits, stops checking in to Iru, and nothing installs
   (this is what happened on Nov 6). The install keeps the Mac awake on its own while it runs,
   but only with the charger in and the lid open

## Part F. Wait for the install (45 to 90 minutes)

1. In Iru, the Mac shows up in **Devices** within a few minutes. Click its name
2. On the **Status** tab, under **Custom Scripts**, find "Sable Trial: bootstrap (nix-config)"
   or "Sable Onboard: bootstrap (nix-config)". It turns to **Pass** after 45 to 90 minutes on
   a new Mac
3. Done when the bootstrap shows **Pass** and the Mac's name is right. The Dock now shows
   Chrome, Slack, Orca, Cursor and the rest
4. FileVault may show **Error** in Iru for the first hour. Check again after the next sync
   before telling anyone
5. Also under **Custom Scripts**, "Sable: Vanta Device Monitor" shows **Pass**. Within a few
   hours, app.vanta.com > Computers lists the Mac with Antivirus passing. Check its owner
   is `<asset tag>@sable.ai`: the hire's email, or the slot's for a trial (`trial1@sable.ai`).
   If not, set the owner there

6. **Trial Mac only: computer use, once per Mac.** Iru's "Sable: Computer use (Orca, Claude,
   ChatGPT)" profile already allows Accessibility and Automation for Orca, Claude and ChatGPT.
   macOS doesn't let any MDM turn on Screen Recording or system audio recording, so someone
   at the Mac does it once, for Orca only. Log in as `sable`, open **System Settings > Privacy & Security >
   Screen & System Audio Recording**, and turn on **Orca** and **Orca Computer Use**
   (use **+** to add any that are missing; Orca Computer Use is inside
   Orca.app, Contents > Resources). Leave Claude and ChatGPT off. Then, under **System Audio Recording Only** on the same
   page, turn on **Orca**. When macOS asks, click **Quit & Reopen**. Trial cleanups don't
   undo this, so it only has to be done again after an erase. The Iru item "ONB computer-use check (read-only)"
   runs daily and only prints what it reads. Its per-device run output is in Iru (the item's
   status, one row per Mac, with the script output in its log; API: `GET https://sable.api.iru.com/api/v1/library/library-items/<id>/status`),
   and the Onboarding bot reads that output the night before each trial; if a switch is off,
   the host turns it on the trial morning before the trialer starts

7. **Every Mac: App Management for Terminal, once per Mac, before anyone runs build-switch by hand.**
   Sable Trial and Sable Trial (idle) Macs get this from the Iru profile "Sable: App Management (Terminal, Ghostty)"
   (mdm/app-management-pppc.mobileconfig, added Dec 13, 2026): check the switches are already on and skip ahead. Sable Onboard
   and Default Blueprint Macs, and iTerm or Cursor's terminal on any Mac, still need the steps below.
   The first Iru bootstrap doesn't need this, but every later `cd /etc/nix-darwin && nix run path:.#build-switch`
   typed in a terminal does (installing a tool, a `sable-doctor` fix, a config update). Without it the run stops at
   `error: permission denied when trying to update apps, aborting activation` (Eliott's trial Mac, Dec 13, 2026).
   Log in as `sable`, open **System Settings > Privacy & Security > App Management**, and turn on **Terminal**.
   If **Ghostty** (or iTerm, or Cursor's built-in terminal) will be used for build-switch, turn that on too. Use **+**
   to add an app that isn't listed (Terminal is in Applications > Utilities). Then quit each of those apps completely
   (**Cmd-Q**, not just closing the window) and reopen it; macOS only applies the switch to a freshly started app.
   Full Disk Access is **not** needed; nix-darwin wants it only when build-switch runs over SSH, which we don't do.
   Trial cleanups don't undo this; redo it after an erase. build-switch checks this first and, if it's off, stops
   before building and prints these same steps

The Mac is ready. Hand it over, or put it away until the trial or start date.

## Part G. The person's first morning

**Trial laptop** (the Onboarding bot has already written the slot's list):

1. Log in as `sable`. Open **Terminal** (Spotlight: Cmd-Space, type Terminal, Return). It must
   be the app called Terminal, not Ghostty or Orca
   (Terminal already has App Management from Part F step 7; if a build-switch ever stops with
   "permission denied when trying to update apps", see "If something goes wrong")
2. Open **1Password** (signed in as the slot's account, e.g. trial1@sable.ai) and unlock it. In
   **Settings > Developer**, check **Integrate with 1Password CLI** is on. `sable-setup` uses it to copy the
   slot's OpenAI and Anthropic keys from **Trial API keys** in the vault **Trial – <slot>** into the Keychain;
   approve the "allow Terminal" prompt with Touch ID or the slot's 1Password password. Nobody pastes a key.
   If setup stops because "Trial API keys" is for another trial (its `TRIAL_ID` differs from `trial-inputs.env`),
   ask the Onboarding bot to rerun `trial-api-keys/push_doc.py` for this trial, then rerun `sable-setup`. If it
   prints "Skipping API keys", fix what it names (the `trial-inputs.env` download, or 1Password) and rerun. When it
   says to close the Terminal windows that were open before the run, close them: they keep the old keys
3. Type `sable-setup` and press Return
4. Follow what it prints. Lines starting `>>` are things a person does: sign in to GitHub as
   the slot's account in the browser that opens; when asked **"Authenticate Git with your
   GitHub credentials?"** answer **No**; sign in to Sable with the slot's Google account; click
   **Add to Chrome** for SableBrowse. Nobody accepts GitHub invites by hand: setup, and each
   Iru check-in, accepts pending invites whose owner is `sable-inc` and leaves other owners pending
5. It ends with a PASS/FAIL list. All PASS: done. It shows `OPENAI_API_KEY in the Keychain` and
   `ANTHROPIC_API_KEY in the Keychain` (values are never shown)

**New hire** (Sable's own accounts are ready: Google, Slack, GitHub in sable-inc, 1Password
invite):

1. They change the password first: System Settings > Users & Groups > `sable` > Change
   Password. Their new password also unlocks the disk at startup; they keep it to themselves
2. They sign in to each app with their @sable.ai Google account: Chrome, Slack, Zoom, Granola,
   Claude, ChatGPT, Linear, Notion, Loom, Wispr Flow, Cursor, 1Password
3. If anyone else ever signed in to GitHub on this Mac, run `gh auth logout` in Terminal first
4. In Terminal, they run `sable-setup` and follow it as above (with their own GitHub account)
   - **Devin Desktop** comes from the `devin-desktop` Homebrew cask (new hires only, never a trial Mac). It
     updates itself and bundles the CLI, so there is no separate CLI install or `devin auth login` step.
     An admin first adds the person as a **Member** at
     <https://sable.devinenterprise.com/org/sable-devin/settings/members?tab=members>. Then the hire opens
     Devin Desktop and signs in with **Devin for Enterprise** using their @sable.ai Google account.
     `sable-doctor` checks the app is installed; it can't see the sign-in
5. After their first week, move the Mac in Iru to **Default Blueprint** (Devices > the Mac's
   name > **Edit device details** > **Edit Blueprint**). See `docs/iru.md`, "New hires after week one"

## Part H. Clean a trial laptop for the next person

A trial Mac is not erased between trialers. It gets a light cleanup at **midnight PT on the
trial's last day**, then a `sable-setup` check. A full erase is the exception and needs Matthew's OK on this exact serial.

1. The Onboarding bot's midnight routine runs the account reset for the slot per the wiki, with
   no per-trial go from Matthew. It is the same routine that runs step 2
2. At the end of the trial's last day, the Onboarding bot's midnight PT routine runs
   `mac-cleanup/trial-light-cleanup.sh` (Origin sable-ai/trial-tools) automatically through
   an Iru custom script, with no per-trial go. That script is the one source for this list.
   It deletes:
   - everything in Desktop, Downloads and Documents
   - local code folders and repos
   - browser profiles, cookies and saved passwords
   - the trialer's keychain items
   - SSH keys (`~/.ssh`)
   - the global git identity (`user.name`, `user.email`) and git credentials
   - API tokens in dotfiles and config (`~/.config`, `.env` files, gh, vercel and npm auth), except
     `~/.config/sable/credentials.json` on a DS slot (the slot's own sable sign-in; never copy it from another machine)
   - app sign-ins: signs out of the trialer's personal apps; keeps the slot's Chrome, Claude Code, Codex, Cursor,
     Claude app, ChatGPT app, Slack and 1Password sign-ins and clears their chats and history (trial-tools KEEP_LOGIN).
     Chrome sync is off on trial Macs (`mdm/chrome-trial-sync.mobileconfig`), so synced history and bookmarks do not come back
3. It leaves Wi-Fi networks, system settings, privacy permissions (Screen Recording, Accessibility), config profiles and Homebrew packages as they are
4. Run the `sable-setup` check and read back that it passes. On a DS slot the package checks can fail on
   this first run; they must pass after the second `sable-setup` described below. The trialer's own apps are signed out. The slot's Chrome, Claude Code, Codex, Cursor, Claude app, ChatGPT, Slack and 1Password sign-ins remain, and on a DS slot so does `~/.config/sable/credentials.json`. GitHub does not: cleanup deletes it, and `sable-setup` signs the slot back in.
   On a DS trial, `sable-doctor` requires `sable --version` and `sable whoami` as that slot's
   own trial account (`trial@sable.ai` on `sable-trial`, `trial1@sable.ai` on `sable-trial1`).
   The package token is in `~/.bunfig.toml` and `~/.config/.bunfig.toml`, not the slot's GitHub login.
   The cleanup removes it. trial-tools `slot-creds` (Iru, every 15 minutes) writes it back from
   `github-trial-packages-token`, but only on a run that freshly fetched `TRIAL_TYPE=ds`. Until that run, the
   DS package checks in `sable-doctor` fail, which is expected. After slot-creds has run on the new list, run `sable-setup` again (it
   installs the CLI and copies the scope to every bunfig path), then read the checks back. If whoami fails, setup runs `sable login --device` and writes
   the URL and code to `/Library/Logs/sable/sable-login-device.txt`. Every other trial type
   must have no `sable` binary, no `~/.config/sable`, and no `@sable-inc` scope in `~/.bunfig.toml`.
5. Full erase (exception only, with Matthew's OK on this serial): in Iru, open the Mac
   (Devices > its name) > the **⋯** button at the top right, next to **Edit device details** >
   **Erase**. The blueprint and asset tag stay the same. The Mac restarts to the first setup
   screen; go to Part E

Erasing a Mac by hand instead of from Iru (when Iru can't; same exception rule): if it's set up, System Settings > General >
Transfer or Reset > **Erase All Content and Settings**. If it's stuck in setup, hold the power
button until **Loading startup options** appears, click **Options**, then **Continue**, and in
the menu bar choose **Recovery Assistant > Erase Mac**.

## If something goes wrong

| You see | It means | Do this |
|:--|:--|:--|
| "Create a Computer Account", or an Apple Account sign-in, during setup | The Mac did not get Sable's enrollment profile. Iru's assignment was missing, or the Mac fetched a stale profile before that assignment | Don't create an account and don't sign in. Do the ADE preflight (`docs/iru.md`, "ADE preflight (required before anyone continues Setup Assistant)"), then erase by hand (Part H, last paragraph, with Matthew's OK) and go to Part E |
| No Remote Management screen | Same | Same |
| Configurator errors on the iPhone | Usually it worked anyway | Check business.apple.com > Devices for the serial before retrying |
| Serial not in Iru after an hour | Apple Business isn't pointing it at Iru | business.apple.com > Devices > Inventory > the Mac > **Assign Device Management** > Iru, then Iru > **Fetch devices** |
| Mac in Iru says "Awaiting enrollment" | Normal before Part E | Nothing; it changes once the Mac reaches Remote Management |
| Wrong name after an hour (Parts D and E, not Part I) | Iru's rename didn't apply | Iru > the device > **⋯** (top right) > **Set device name** > `sable-<asset tag>` |
| Bootstrap or "Sable: Vanta Device Monitor" Failed, output says `asset tag must be the email before the @` | The asset tag includes `sable-` (the Mac is named `sable-sable-…`) | Iru > the device > **Edit device details** > **Edit asset tag** > type only the email before the @ (`xavier`, not `sable-xavier`) > save. On a hand-enrolled Mac (Part I), also set System Settings > General > Sharing to `sable-` plus that tag. Leave the Mac logged in. The next bootstrap corrects a `local.nix` that already says `sable-sable-xavier` when the profile matches. If Vanta's owner is `sable-xavier@sable.ai`, set it to the real email in app.vanta.com > Computers. Details: `docs/iru.md`, "Asset tag typed with a sable- prefix" |
| Bootstrap Failed, output says `local.nix has hostname` and `was not rewritten`, and says the profile matches | The profile is right, but the doubled hostname line was not rewritten | On the Mac, with the real names: `sudo perl -pi -e 's/networking.hostName = "sable-sable-xavier";/networking.hostName = "sable-xavier";/' /etc/nix-darwin/local.nix` then `sudo chown sable /etc/nix-darwin/local.nix`. That edits only that hostname line |
| Bootstrap Failed, `local.nix exists with a different profile or hostname` | The file's profile or hostname is some other mismatch | Don't edit the file. Send Matthew `/var/log/sable-bootstrap.log` |
| Bootstrap still **Pending** and **Last check-in** is old (more than 20 minutes) | The Mac is asleep, at the login screen, or off the network | Plug it in, open the lid, log in as `sable`, check Wi-Fi. Within a few minutes Last check-in updates and the bootstrap starts |
| "Sable: Vanta Device Monitor" Failed | Its output says why: usually the Vanta key is missing from the Iru item, or the Mac isn't named `sable-<asset tag>` yet | Send Matthew the output. A missing key: he fills it in the Iru item. A missing name: fix the asset tag (Part D) |
| Wrong or no owner in Vanta | The asset tag isn't the email's first part | Set the owner in app.vanta.com > Computers, and fix the asset tag in Iru |
| Bootstrap shows Failed | Something in the install | Leave the Mac on and logged in; send Matthew the device page link. The log is `/var/log/sable-bootstrap.log` on the Mac |
| FileVault shows Error | Usually just early | Check again after the next sync |
| `error: permission denied when trying to update apps, aborting activation` from `nix run path:.#build-switch` (or darwin-rebuild), or build-switch's preflight saying App Management is off | The terminal app doesn't have macOS App Management, so nix-darwin can't update the apps in /Applications/Nix Apps. Nothing was changed | System Settings > Privacy & Security > App Management: turn on the terminal you ran it in (Terminal, Ghostty, iTerm or Cursor; **+** to add it). Quit that app with **Cmd-Q**, reopen it, and run `cd /etc/nix-darwin && nix run path:.#build-switch` again. Full Disk Access is not needed. If the switch is already on, turn it off and on, then Cmd-Q and reopen. Part F step 7 |
| `sable-setup` says "stopped: ..." | A missing input or sign-in | Read the line; it says what's missing. Send it to the Onboarding bot or Matthew |
| `error: sable.homebrewAdmin is on, but ...; aborting activation` | `local.nix` opts in to the Homebrew admin, but `sableadmin` is missing, not hidden, not an admin or has no home folder. Nothing was changed | Fix `sableadmin` in Iru, or remove the `sable.homebrewAdmin` line from `/etc/nix-darwin/local.nix`, then rerun build-switch. Part J |

## Part I. Only if Apple Business can't take the Mac at all

Use this only when Matthew says so (for example a Mac that Configurator can't add). It's the
one case where you create the account yourself:

1. Setup Assistant: create an admin account with the short name exactly `sable` and the
   password from 1Password item **Trial-pw** in vault `Trial – <slot>`, then log in
2. System Settings > General > Sharing > set the name to `sable-<asset tag>`
3. Enroll at Iru: Enrollment > tab **Manual Enrollment**, use the blueprint's enrollment
   code there, and follow the link on the Mac. Then in Iru: Devices > the Mac's name > **Edit device details** > **Edit asset tag** >
   type the asset tag from Part A > save
4. Continue at Part F

## Part J. Homebrew admin, so `sable` can be a standard user (trial Macs, BOT-6038)

Out of the box `sable` owns Homebrew (`/opt/homebrew`) and every `brew bundle` runs as `sable`, so `sable`
must be an admin. With `sable.homebrewAdmin = true;` in `/etc/nix-darwin/local.nix`, a hidden IT admin,
`sableadmin`, owns and runs Homebrew instead (`homebrew.user` and `nix-homebrew.user` in
`module/darwin/default.nix`). `sable` stays `system.primaryUser`, which needs no admin rights, so the dock,
Finder and system settings still apply to it. The setting is off by default: turn it on for trial2 first,
and for the other trial Macs only after every check below passes there.

What activation does when it's on:

- **Before changing anything** it checks that `sableadmin` exists, has a UID below 500 (hidden), is in
  `admin` and has a home folder. If not, it stops with `error: sable.homebrewAdmin is on, but ...` and
  nothing is changed. Without this check, nix-homebrew's own setup (`id -u`, `dscl`) fails part way through
- **Ownership:** it gives every file under `/opt/homebrew` not owned by `sableadmin` to `sableadmin`
  (links themselves, never their targets). nix-homebrew's `autoMigrate = true` does not do this: it acts
  only on a Homebrew that nix-homebrew doesn't manage yet (it deletes that Homebrew's own repository and
  keeps the installed packages), and a prefix that has `/opt/homebrew/.managed_by_nix_darwin` keeps its
  owner. It chowns only `Library` and the folders it creates. After the first run this step finds nothing
- Apps already in `/Applications` keep their owner (`sable`), so their own updaters keep working. Casks
  installed after the switch belong to `sableadmin`
- When the configuration about to be built has the option on and `sableadmin` is an admin, the Iru
  bootstrap and update add `sableadmin` to their temporary passwordless sudo rule, removed when the run
  ends, because pkg casks (`zoom`, `1password-cli`) and zap cleanup call `sudo` as the Homebrew user
- `sable-doctor` checks `sableadmin` when the running system has `/etc/sable-homebrew-admin` (the option writes it)

Once `sable` is a standard user it can't run `sudo`. Iru updates still work. To rebuild by hand, log in as
`sableadmin` (or `su sableadmin` in Terminal) and run
`cd /tmp && sudo /run/current-system/sw/bin/darwin-rebuild switch --flake path:/etc/nix-darwin#aarch64-darwin`.
Known gap: every Iru bootstrap or update run still gives `sable` passwordless sudo while it runs.

**Test plan on trial2** (as `sable`, still an admin, until step 6):

1. Before Iru creates `sableadmin`: add `sable.homebrewAdmin = true;` inside the braces of
   `/etc/nix-darwin/local.nix` and run `cd /etc/nix-darwin && nix run path:.#build-switch`. It must stop with
   `the user sableadmin does not exist`, and `stat -f %Su /opt/homebrew` must be unchanged
2. In Iru, create the hidden admin `sableadmin` (UID below 500, admin, home folder; its password goes in
   1Password, never in a doc). Check: `dscl . -read /Users/sableadmin UniqueID NFSHomeDirectory` and
   `dseditgroup -o checkmember -m sableadmin admin`
3. Run build-switch again. It prints `handing /opt/homebrew to sableadmin...` and ends with `switched`.
   If a pkg cask (`zoom`, `1password-cli`) or zap cleanup needs sudo, macOS asks for **`sableadmin`'s**
   password, not `sable`'s: have it ready. If the run stops after the hand-off line, rerun build-switch (the
   hand-off and `brew bundle` pick up where they stopped) or roll back (below).
   `find /opt/homebrew ! -user sableadmin | head` prints nothing. Run it once more: no hand-off line this time
4. `sable-doctor` passes `sableadmin exists`, `sableadmin is hidden`, `sableadmin is an admin` and `sableadmin owns /opt/homebrew`, and
   warns that `sable` is still an admin
5. Note the owner of each self-updating app: `stat -f %Su /Applications/{Cursor,"Google Chrome",Claude,ChatGPT,zoom.us}.app`
6. Demote `sable` to a standard user in Iru. Log out and back in as `sable`
7. Self-updating casks, as `sable`: Cursor > **Check for Updates** and Chrome > `chrome://settings/help` must
   update (or say up to date) without asking for an admin password; same for Claude, ChatGPT and Zoom. An
   app owned by `sableadmin` that asks for an admin password fails this step: write down which, fix it with
   `sudo chown -R sable "/Applications/<App>.app"` as `sableadmin`, and report it
8. `brew install hello` as `sable` must fail (not writable); `sable-doctor` has no new FAIL and no admin warning
9. Rebuild by hand as `sableadmin` (command above), then let the next Iru update run (after a fleet release)
   and check its bootstrap item passes

**Rollback** (the generation rollback, `darwin-rebuild --rollback`, does not undo the ownership change):

1. Make `sable` an admin again in Iru (or, as `sableadmin`: `sudo dseditgroup -o edit -a sable -t user admin`)
2. Remove the `sable.homebrewAdmin` line from `/etc/nix-darwin/local.nix`
3. Give Homebrew back: `sudo find /opt/homebrew ! -user sable -exec chown -h sable {} +`
4. As `sable`, run `cd /etc/nix-darwin && nix run path:.#build-switch`; `sable-doctor` no longer shows the
   `sableadmin` lines. Delete `sableadmin` in Iru only after this passes
