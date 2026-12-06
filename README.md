# Donut Manager 2.7 — Java + Bedrock (experimental)

A Java and experimental Bedrock Edition account manager for servers you own or where automated clients are explicitly allowed. Built around the Mineflayer Git revision used by NotIND/donut-manager 1.0.0. This clean-source release replaces the dashboard/backend, retains standard Microsoft device sign-in and optional authorized SOCKS5, and uses same-origin HTTP polling instead of Socket.IO. No AFK-check bypass, anti-cheat bypass, provider-block bypass or proxy rotation is included. Server kicks and proxy denials stop the bot; respect the destination server's rules.

## What's new in 2.7

- Java and Bedrock profiles share one dashboard, with separate endpoints and authentication caches. Bedrock uses pinned bedrock-protocol 3.61.0 and JS RakNet; it needs Node 24+, outbound UDP and the correct explicit protocol version. The default 1.26.60 is a library default, not a verified DonutSMP version. The project supports recent version choices from 1.21.130 through 1.26.60.
- Bedrock Microsoft device-code login, Xbox gamertag display, start/stop, normal chat and slash commands, home-on-spawn, retry budget, server-reported chunk radius and received chunk-packet counter. No automatic retries on explicit server kicks or authentication failures.
- Bedrock is a protocol-only client: no complete movement/physics, hold-sneak, Java SOCKS5, world decoding or textured viewer for Bedrock. Those controls remain available for Java. Servers requiring full gameplay simulation may not support long-running Bedrock AFK. No 401 bypass or guaranteed login.
- Bedrock dependencies install in private `.runtime/bedrock/` with native build scripts disabled. Java remains available if the Bedrock setup fails. A runtime check using the actual installed protocol library is included. The npm registry was unavailable in the build environment, so no real dependency installation or Bedrock login/UDP session was verified.
- Java correction logs are rate-limited to one entry per 15 seconds per bot; counters remain cumulative. This does not modify scaffolding physics.

## Retained Java features (2.6)

- Displays the verified Minecraft in-game name (IGN) from Microsoft profile authentication or a successful Minecraft connection, stores it locally, and restores the last known name after restart. This does not guarantee that cached authentication remains valid. Profile labels are still independently editable; search includes the IGN.
- Stop closes the actual local Minecraft socket and reports STOPPING until closure. Pending home commands and retries are cancelled. Late socket attachment is rejected after a session has stopped. Server-side stale sessions can still take time to clear.
- **Textured player view:** a read-only WebGL scene with a CPU-rendered fallback, with official version-matched Minecraft Java block textures, supported vanilla blockstate/model geometry, directional face shading and first-person camera. Select 16, 24 or 32 blocks of viewer radius; the host samples only cached blocks and refreshes while open (not additional server chunks). Drag to look around locally and Reset camera to follow the bot. Common hostile mobs use approximate textured cuboids; unsupported entities use markers. Not a full game client: exact entity meshes, skins, fluids, lighting, particles, animations, custom resource packs and some model variants are not reproduced. The viewer never sends movement or interaction packets. On first use, the host downloads the official client JAR for the connected version from Mojang, checks the metadata SHA-1 and stores it under private `data/viewer-assets/` (typically tens of MB per version). Outbound HTTPS to Mojang is required. WebGL is preferred; the CPU fallback works without it and uses a lower resolution (up to 640 pixels wide). No separate port or new npm dependency. The live download and actual Minecraft rendering have not been verified in the build environment; see TESTING.md.
- Corrects the startup version label and keeps the existing recovery settings, full-screen chat and diagnostics.

## Recovery features introduced in 2.4

- Each bot has an **Auto recovery & reconnect** section. Enter a permitted slash command (e.g. `/home afk`), or leave blank to disable. Set a delay of 1–60 seconds (default 5) after the first successful spawn on every connection, including manual Start after Stop. The command is sent once per connection, never while stopped, and is not retried on failure. Save settings before starting. Do not enter passwords or secret commands; the command is stored in the private profile and displayed to dashboard users.
- Choose 0–1,000 automatic reconnect attempts (default 10 for new and existing profiles without a saved limit) or Unlimited. The budget counts all automatic connection attempts in the current manual Start run, including successful ones. Manual Stop followed by Start resets the budget. Global auto-reconnect must be enabled. Explicit server kicks still stop the bot. No automatic return is guaranteed: the server must permit and accept the home command. Recovery status reports local submission only.

- Chat commands without signable arguments use the appropriate modern unsigned command packet without consuming pending acknowledgement state. The local compatibility patch targets the inspected minecraft-protocol 1.68.0 source; see upstream [#1525](https://github.com/PrismarineJS/node-minecraft-protocol/pull/1525) and [#1541](https://github.com/PrismarineJS/node-minecraft-protocol/pull/1541). It does not disable chat signing, bypass server permissions or guarantee `/tpa` acceptance. The patch fails explicitly if its dependency/source no longer matches.
- Chat feedback distinguishes an observed local protocol write from unverified submission. Only an actual server response or game action confirms delivery/acceptance. Manual chat commands are never automatically resent; an explicitly saved recovery command runs once per new connection.
- Captures readable, redacted disconnect/kick reasons, including client errors, with a bounded local diagnostic journal. Known transient transport errors trigger reconnect when enabled; server kicks, authentication/protocol errors and explicit proxy failures still stop.
- Tracks observed settings-packet view distance, loaded chunk columns, server-reported distances, position corrections, deaths, and cumulative online/offline time from the first start in the current manager process. Offline time includes intentional stops and connection setup. Chunk count is a client-cache measurement, not a server ticking guarantee. Coordinates remain hidden.
- See `SETUP_2.7.txt` for a new repository and end-to-end Ubuntu deployment, including your existing 24/7 service.

## Existing features retained

- Black and graphite dashboard with high-contrast lime accents, responsive account cards, profile search/status filters, rename, bulk start/stop.
- Per-profile requested view distance: integer 2–32 chunks, default 12; save while offline or apply to online clients using `bot.setSettings({viewDistance: n})`. Saved preferences reapply on reconnect/spawn. Actual chunk delivery is limited by the server.
- Read-only **server view distance** and **server simulation distance** from login and subsequent server packets. For `donutsmp.net` and its subdomains, the dashboard also shows a user-specified 7-chunk simulation reference; actual server packet values are displayed separately under Reported, including when they differ from 7. Other servers show packet telemetry only. Unknown reported values are shown as not reported. Simulation distance is NOT a client setting; changing it requires server-side authority (e.g. Paper's server API).
- Host CPU, RAM, process RSS and manager uptime; per-profile ping, health, hunger, uptime, connection/drop/retry counts. Unsupported telemetry shows `—`. CPU/RAM represent the OS as reported by Node, not necessarily a container's quota.
- Full-screen mobile chat and large desktop chat console with a persistent composer, readable timestamps, outgoing-message highlighting, jump-to-latest and scroll-position preservation (latest 200 messages per profile, in memory). Coordinates are no longer displayed in the dashboard. Manual sneak toggle and saved preferences.
- Microsoft sign-in via official device-code dialog; no Microsoft passwords requested. Each simultaneously connected profile requires its own licensed Java account.
- Automatic 2–6 second reconnect for supported unexpected network losses, with countdown. Per-profile reconnect budget applies to those failures. Manual stop, kicks, auth/protocol errors and proxy negotiation failures stop instead. Explicitly start desired bots after a manager restart.
- Activity alerts, optional browser notifications (permission and open dashboard required), local private backup command, Ubuntu systemd setup.
- HTTPS plus random admin password for public Ubuntu mode, loopback-only local mode on Termux/Windows, host/origin checks and request-header protection. Proxy credentials and device codes are excluded from ordinary state responses.

## Upgrade from 2.0 through 2.5

This release updates command handling, diagnostics and the dashboard, not the account database. Back up private data locally, stop the running manager, replace the complete tracked application source (including scripts, tests, launchers and package metadata), and restart using the existing launch method. Keep `data/`, credentials, authentication caches and TLS files private and unchanged. Do not run two instances on the same port.

## Publish to your GitHub repository

1. Extract the ZIP. It contains the **repository contents**, not a preinstalled application. Replace the old tracked application files in `NotIND/donut-manager` on branch `main` (including old `src`, `public`, `tests`, launch scripts and README). Do not merge old test files or the old version's `package-lock.json` with this release. If using GitHub web uploads, remove obsolete tracked files first. Keep the repository history if desired; you do not need to delete the GitHub repository.
2. Ensure `.gitignore` is included, and **never publish** `data/`, `backups/`, `.runtime/`, `node_modules/`, Microsoft auth caches, `.pem` files or VPN credentials. The ZIP contains none of these. If secrets were ever committed, deleting files in a later commit is not sufficient: rotate credentials and remove them from Git history as appropriate.
3. Commit the files to `main`. The commands below default to that repository. For a separate repository (e.g. `NotIND/donut-manager-v27`), follow `SETUP_2.7.txt` or set `DONUT_REPO` to the matching Git HTTPS URL when running its installer. They install/launch the version that is actually published there. Review installer scripts before executing them. A new lockfile is generated by `npm install` on the target machine; dependency installation was not verified in the build environment. After a successful fresh install, review and commit the generated `package-lock.json` if reproducible installs are desired.

## One-line install and launch — three devices

These commands are for **after publishing** the new source. They clone into `~/donut-manager` or fast-forward a matching Git checkout, install prerequisites/dependencies, and launch the dashboard. They do not automatically remove old accounts or stop old services. Do not run two managers on the same port.

### 1. Ubuntu VPS (public HTTPS dashboard)

Run as the normal `ubuntu` user with sudo access. Root is supported for the foreground installer but not recommended.

```bash
sudo apt-get update && sudo apt-get install -y curl ca-certificates && curl -fsSL https://raw.githubusercontent.com/NotIND/donut-manager-v27/main/install.sh -o /tmp/donut-install.sh && bash /tmp/donut-install.sh --public
```

Enter the AWS-assigned public IPv4 when prompted, not a VPN exit address. Default TCP port 3000. Example: `https://3.27.220.144:3000` if that is still your instance address. Restrict the AWS inbound rule and any active OS firewall to your trusted client IP. No firewall is changed automatically. The installer fetches Node.js 24 LTS from nodejs.org if Node 24+ is absent, checks the published SHA-256 file, and creates a self-signed TLS certificate. Verify the printed certificate fingerprint through your trusted SSH session before entering a password. If unable to verify, use a private SSH tunnel in local mode instead.

### 2. Android (Termux)

Use a supported, updated Termux installation, as a normal user. Do not use root. Internet access and available storage are required.

```bash
pkg install -y curl && curl -fsSL https://raw.githubusercontent.com/NotIND/donut-manager-v27/main/install.sh -o "$HOME/donut-install.sh" && bash "$HOME/donut-install.sh"
```

Open `http://127.0.0.1:3000` on the same phone. Termux may be suspended by Android power management; it is not a guaranteed 24/7 host. If needed, keep it active and permit background operation through Android settings. Native dependencies, if any, can require additional build tools on the particular device.

### 3. Windows 11 (PowerShell)

Winget available; the installer can prompt for Git and Node.js installation approvals. The execution policy below applies only to the child PowerShell process, not system-wide. Review the downloaded script before unblocking it.

```powershell
$s=Join-Path $env:TEMP 'donut-install.ps1'; Invoke-WebRequest -ErrorAction Stop 'https://raw.githubusercontent.com/NotIND/donut-manager-v27/main/install.ps1' -OutFile $s; Get-Content $s; if ((Read-Host 'Run reviewed installer? Type YES') -eq 'YES') { Unblock-File -Path $s; powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $s }
```

Open `http://127.0.0.1:3000`. Closing the foreground PowerShell/Command Prompt stops the manager; this release does not install a Windows service. Keep local dashboard access restricted to your own device. Use a separate private Windows account and protect its data with OS permissions.

## Run from the extracted ZIP instead

GitHub publishing is optional for running from a local extracted directory. First ensure Git, Node 24+, curl, openssl (Ubuntu public mode), and system tools are installed, as appropriate. Open a terminal in the extracted folder:

| Platform | Command |
|---|---|
| Ubuntu public HTTPS | `bash start.sh --public` |
| Ubuntu local HTTP | `bash start.sh --local` |
| Termux | `bash start.sh` |
| Windows | `cmd /c start.cmd` |

Linux/Termux startup reuses a local Node runtime if available. Dependencies are installed on first launch and when package.json changes (`FORCE_INSTALL=1 bash start.sh` forces reinstallation). Windows runs npm install at launch. Use `PORT=8443 PUBLIC_IP=YOUR_IP bash start.sh --public` for a different Ubuntu port. Replace YOUR_IP with the assigned IPv4. On Windows, set `$env:PORT='8443'` before running `cmd /c start.cmd`.

## Clean installation on an existing Ubuntu VPS

**Data loss warning:** the user may choose a fresh installation, but it is not required. First stop the existing service; privately back up or rename the entire installation. This also allows rollback if the new version is incompatible. Do not upload the backup.

```bash
sudo systemctl disable --now donut-manager
cd ~
if [ -d "$HOME/donut-manager" ]; then mv "$HOME/donut-manager" "$HOME/donut-manager-old-$(date +%Y%m%d-%H%M%S)"; fi
sudo ss -lntp 'sport = :3000'
```

If a process is still listening, check it belongs to the previous manager before stopping it. Do not kill arbitrary services. If you used tmux/PM2, stop the old manager there first. Now run the Ubuntu one-line installation above. This creates a new `data/` directory and password. The old data in the renamed directory stays private. Delete the old directory only after verifying the new version and if you are sure you no longer need the credentials.

## Keep the Ubuntu dashboard running after closing SSH

After a successful foreground run, press Ctrl+C to stop the foreground server (the new service cannot bind the same port while it is running). Then run as the normal VPS user:

```bash
cd ~/donut-manager && PORT=3000 PUBLIC_IP=3.27.220.144 bash scripts/systemd-install.sh
```

Replace the address if AWS changed it. The helper writes `donut-manager.service`, enables startup at boot, and restarts on process failure with a five-second delay. It never changes OpenVPN or other network settings. Service restart does not automatically start the individual bot sessions.

```bash
sudo systemctl status donut-manager --no-pager
sudo journalctl -u donut-manager -n 40 --no-pager
sudo systemctl restart donut-manager
sudo systemctl stop donut-manager
sudo systemctl start donut-manager
```

Start bots from the dashboard and verify they are online. If the service remains active and the dashboard is accessible, you can close SSH/Termux; the VPS must remain running. A VPS reboot disconnects bots; start them again after the manager returns.

### Admin password and dashboard TLS

Public mode automatically creates a random password in `data/dashboard-password` with private Unix permissions. Username: `admin`.

```bash
cat ~/donut-manager/data/dashboard-password
openssl x509 -in ~/donut-manager/data/tls-cert.pem -noout -fingerprint -sha256
```

Never share this password. Local mode is not authenticated and binds only loopback; anyone with local access to the host could use it. Public mode requires TLS and Basic authentication on every API/static request, not just the home page. The certificate is self-signed. Use a trusted IP allowlist and verify certificate fingerprints; for greater assurance prefer a trusted reverse proxy or a private SSH tunnel. For Ubuntu local mode, from another device run `ssh -N -L 3000:127.0.0.1:3000 USER@VPS_IP` and open `http://127.0.0.1:3000` locally. Replace USER and VPS_IP; include your own SSH identity argument if needed.

## Daily use

1. Save a permitted Java server's hostname, port and version (e.g. 1.21.11, if supported). Auto-detect is available when version is blank, except for configured SOCKS5 profiles.
2. Add a profile by name and licensed Microsoft account email. Use the device-code dialog and official Microsoft link. Do not share the displayed code. Use the matching Microsoft account. The dashboard never asks for your Microsoft password. Start the bot after authentication; wait for ONLINE.
3. Set the per-profile render distance, then click Apply. The value is saved locally and sent to an online bot. It is a request, not a guarantee of delivered chunks. The read-only server simulation value is updated when the server reports it. It cannot be adjusted from Donut Manager.
4. Select and start multiple profiles if the server rules and your hardware allow. The profile count is not capped by the app. Use Stop or Stop all to cancel pending reconnects.
5. Use chat and the standard hold-sneak control only where permitted. No automatic messages or AFK-check bypass are added. Do not enter secrets into chat.
6. Browser alerts are best-effort, while the dashboard is open. Chat history and runtime counters are bounded/session-local and reset on restart. The recent diagnostic activity journal is stored privately in `data/diagnostics.jsonl`; it is bounded and compacted, not an indefinite audit trail.

### Optional authorized SOCKS5

Stop the bot and finish any sign-in before editing proxy. Save explicit Minecraft version and actual server host/port. Enter a trusted proxy's hostname/IPv4 and port; optionally enter both username and password. When editing authenticated settings, re-enter both credentials; empty fields remove authentication. Minecraft connection is proxied, but account sign-in and dashboard requests are not. No direct fallback if the tunnel fails. This release deliberately stops on all proxy negotiation failures rather than automatically retrying potentially explicit denials. Start manually after correcting an authorized proxy's configuration. Plain SOCKS5 does not encrypt its own authentication exchange; use only on trusted/protected networks. Proxy credentials and auth caches are private local data, not encrypted at rest by this application.

## Backup and subsequent updates

Stop the manager first for a consistent backup of account/auth data. Run from the installation directory using Node 24+ (on Ubuntu if the runtime is local: `export PATH="$PWD/.runtime/node/bin:$PATH"`).

```bash
node scripts/backup.js
```

Backup directories under `backups/` contain private credentials. Do not upload them. On Windows use OS ACLs to restrict access. To restore, stop the manager, preserve the current `data/` privately, and copy the intended backup directory to `data/`. Never copy other users' credentials.

For an already installed Ubuntu systemd deployment, after publishing a future version to GitHub:

```bash
cd ~/donut-manager && sudo systemctl stop donut-manager && git pull --ff-only && sudo systemctl start donut-manager
```

The startup script installs updated dependencies if needed. If the pull fails, inspect the error and restart the previous version if appropriate. Do not force-reset local changes. The private data directory is not replaced. For Termux and Windows, stop the foreground manager and repeat the relevant one-line installer. For local edits, inspect `git status` before updating.

## Troubleshooting

- **Port already in use:** `sudo ss -lntp 'sport = :3000'` on Ubuntu. Stop the confirmed old manager or use another port. Do not run foreground and systemd instances together.
- **npm not found:** start.sh can provision a project-local Node runtime on supported Ubuntu architectures. For manual commands: `export PATH="$PWD/.runtime/node/bin:$PATH"` from the project folder. Termux uses `pkg install nodejs-lts`; Windows uses Node LTS from winget.
- **Dashboard can't open:** check service status and logs, confirm correct port and AWS-assigned IPv4, allow only trusted inbound IPs, verify HTTPS fingerprint. The project does not manage VPN routing.
- **Authentication failure:** verify a licensed Java account and retry the official device login manually. Check version compatibility. No live Microsoft login was tested for this release.
- **TPA or other command fails:** inspect chat feedback and Activity. A local packet write is not an acknowledgement. Check the server response, actual kick reason and whether the command is permitted. Do not resend blindly.
- **Farm output differs:** compare exact AFK position, elapsed time actually online, deaths/corrections, server-reported view and simulation distance, and loaded columns on an authorized test server. The dashboard cannot alter the server tick radius or guarantee a farm yield.
- **Protocol patch fails:** do not force it onto a different dependency. Save the exact error, check the installed versions with `npm ls mineflayer minecraft-protocol`, and restore the previous known working installation if needed.
- **Simulation distance not reported:** server/protocol may omit it; the manager never substitutes the requested view distance for simulation distance. The DonutSMP 7-chunk reference is not independently verified and is not a server-reported value.

## Tests and known limitations

Run `node --test` (or `npm test`) from the repository with Node 24+. OpenSSL is used by the local HTTPS test. See `TESTING.md` for checks and limitations. The source release retains the pinned Mineflayer Git revision and pins its minecraft-protocol dependency to 1.68.0 via an npm override. A narrowly scoped, version- and source-checked local patch is applied by postinstall and checked at startup. A live dependency installation, real Microsoft authentication, real server connection and fresh launches on target devices have not been validated here. No claim of compatibility with every Minecraft version or server is made.

## Bedrock first-run validation (on the target host)

After the dashboard launches, use a second SSH session and run:

```bash
cd ~/donut-manager
export PATH="$PWD/.runtime/node/bin:$PATH"
node --version
node scripts/check-bedrock.js
```

If the runtime is missing, run `node scripts/install-bedrock.js`, then rerun the check. Use `DONUT_SKIP_BEDROCK=1 bash start.sh` to launch Java-only if necessary (stop the service before launching a foreground instance). The installer downloads dependencies from npm/GitHub; do not force an unsupported version or disable authentication. The smoke check verifies actual serialization only, not online acceptance.

Save the Bedrock server host, UDP port (normally 19132) and its supported version in Server settings. Add a Bedrock profile, complete Microsoft device-code authentication, wait for the Xbox gamertag, then Start. Test a single account on a server that allows automated clients. Observe ONLINE, chat responses, server-reported radius and received chunks. Test a permitted `/home` command, Stop, and manually restart. Check Activity for precise failures. If a 401 persists, verify the account has legitimate Bedrock access and Xbox multiplayer permissions. Use the official client to confirm account access; do not attempt to bypass server or account restrictions. No external UDP ingress rule is necessary for a client; outbound UDP and return traffic must be allowed.

**Preserve existing data:** stop old service, privately rename its directory, clone the new source, then `cp -a "$OLD/data" "$HOME/donut-manager/"` (where OLD is the saved old path) before starting. Do not upload the data, runtime or backup to GitHub. Existing Java account settings and authentication directories are kept. Do not start the same account in two editions if the server prohibits it.

## Combined dashboard update

Includes Java/Bedrock tabs, five read-only local VPN interface indicators, and saved per-profile planning labels with five assigned profiles per slot, counted across both editions. These are planning labels, not actual VPN routing, public exit IP discovery, or additional server account allowances. Existing over-capacity assignments must be reduced manually. For an existing 2.7 installation, deploy only the five changed dashboard/server files to retain local Bedrock transport and serializer fixes. Back up those files first and stop the manager during deployment. Keep data and credentials private.
