# Changelog

## [v0.1.9]

The new stable version after `v0.1.7`. On Linux, take it: no earlier package opens its
window. It is the same as `v0.1.9-rc1` and holds everything from `v0.1.8`, which stayed a
pre-release.

**Upgrading from `v0.1.7`?** Have your 24 words and a copy of your `channel.backup` file.
Close Lokinode, install this version over it and unlock your wallet as before. Nothing has
to be reset: the wallet and the channel database keep their format.

- The first start prepares the block header index once, so it can take longer.
- If your `flnd.conf` sets `tor.v2`, take that line out first: the option is gone, and
  the node doesn't start with it.
- A program of your own that calls the node's old `SendPayment`, `SendToRoute` or
  `TrackPayment` has to move to their V2 calls. Lokihub uses V2 already.

**Going back to `v0.1.7`?** You can, on the same data: close Lokinode and install `v0.1.7`
over it.

- Leave the data folder as it is. Never put an older copy of it back: with open channels,
  that can cost you the coins in them.
- Don't go back if you set `db.backend` to `sqlite` or `postgres` in `flnd.conf`. We haven't
  tried it, and the old version could take closed channels for open ones.
- On Linux it doesn't help: the app of `v0.1.7` opens no window.

### Changed

- Settings -> About: the Discord link is gone. "Join us" leads to
  https://docs.flokicoin.org/join. Our community is on Nostr, the way in opens soon.
- `flnd` 0.1.21-beta -> **0.2.7**, `go-flokicoin` 0.25.13-alpha -> **0.26.5**,
  `walletd` 0.1.8-beta -> **0.2.4**, `flokicoin-neutrino` 0.16.6-beta -> **0.17.4**
  and `lightning-onion` 1.0.1-alpha -> **1.0.5**.

### Fixed

- **Linux: the app opens its window**, from the `.deb` packages and the AppImages.
- A new node with no saved peers finds its first one through the start addresses again.
- Lokihub can sign its transport announcement with Lokinode's node. (#47)

### Security

- Builds with Go 1.26.12 and updated `grpc`, `echo`, `x/net` and `compress` libraries,
  which carry the fixes for the reachable advisories found since `v0.1.7`.

### Known limits

- Linux AppImages need WebKitGTK installed on your system: without it, the app ends right
  after the start. Files with `ubuntu24.04` in their name need `libwebkit2gtk-4.1-0`, the
  others `libwebkit2gtk-4.0-37` (package names on Ubuntu). The `.deb` asks for it by itself.

### Tested

- With `v0.1.9-rc1`, on a private test chain, not a real network: a node with an open channel
  went from `v0.1.7` to the new version, back, and up again on the same folder. It kept its
  identity, coins and channel, paid both ways each time, and closed the channel at the end.
- Each `.deb` and AppImage build must open its window and draw its page before the release
  is published.

Not tested: the upgrade and going back in the Windows and macOS apps, and installing or
starting the RPM packages.

## [v0.1.9-rc1]

⚠️ **Release candidate.** On Linux, take this one: no earlier Linux package opens its
window. On Windows and macOS, stay on `v0.1.7` unless you want to test.

### Fixed

- **Linux: the app opens its window.** Every Linux package up to `v0.1.8` was built without
  its window code: it ended right after the start. The AppImages for arm64 and for
  Ubuntu 24.04 also lacked their program loader. Each `.deb` and AppImage build must open
  its window and draw its page before the release is published. RPM packages have no
  installation or startup check.
- **Linux: the AppImages no longer open an empty window.**

### Known limits

- Linux AppImages need WebKitGTK installed on your system: without it, the app ends right
  after the start. Files with `ubuntu24.04` in their name need `libwebkit2gtk-4.1-0`, the
  others `libwebkit2gtk-4.0-37` (package names on Ubuntu). The `.deb` asks for it by itself.

Everything else is as in `v0.1.8`. Coming from `v0.1.7`? Read its upgrade notes below.

## [v0.1.8]

The first stable build of the 0.1.8 line. It takes everything from `v0.1.8-rc1` to
`v0.1.8-rc4`, on the released Flokicoin libraries instead of their candidates.

**Upgrading from `v0.1.7`?** Close Lokinode, install this version over it and unlock
your wallet as before. Nothing has to be reset or migrated: the wallet and the channel
database keep their format. Before you start, have your 24 words and a copy of your
`channel.backup` file.

- The first start prepares the block header index once, so it can take longer.
- Going back to `v0.1.7` has not been tried. Never put an old copy of your node's data
  folder back once the new version has run with open channels: that can cost you the
  coins in them.
- If your `flnd.conf` sets `tor.v2`, take that line out first: the option is gone, and
  the node doesn't start with it.
- A program of your own that calls the node's old `SendPayment`, `SendToRoute` or
  `TrackPayment` has to move to their V2 calls. Lokihub uses V2 already.

### Changed

- Settings -> About: the Discord link is gone. "Join us" leads to
  https://docs.flokicoin.org/join. Our community is on Nostr, the way in opens soon.
- `flnd` 0.1.21-beta -> **0.2.7**, `go-flokicoin` 0.25.13-alpha -> **0.26.5**,
  `walletd` 0.1.8-beta -> **0.2.4**, `flokicoin-neutrino` 0.16.6-beta -> **0.17.4**
  and `lightning-onion` 1.0.1-alpha -> **1.0.5**.

### Fixed

- A new node with no saved peers finds its first one through the start addresses again.
- Lokihub can sign its transport announcement with Lokinode's node: release builds left
  the `signrpc` service out. (#47)

### Security

- Builds with Go 1.26.12 and updated `grpc`, `echo`, `x/net` and `compress` libraries,
  which carry the fixes for the reachable advisories found since `v0.1.7`.

### Not tested

- Opening a channel and paying with this build, and upgrading a node that holds
  channels.

## [v0.1.8-rc4]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing the dependency update below, stay on `v0.1.7`.

Updates Go and three libraries to clear newly published security advisories.

### Changed

- Settings -> About: the Discord link is gone. "Join us" leads to the page on how
  to join our community on Nostr.

### Security

- Builds with Go 1.26.12, `labstack/echo` v4.16.3, `golang.org/x/net` v0.64.0 and
  `klauspost/compress` v1.20.2, which carry the fixes for the fourteen reachable
  advisories (GO-2026-6859 through GO-2026-7052) that govulncheck reported.

## [v0.1.8-rc3]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing the fix below, stay on `v0.1.7`.

Fixes release builds that shipped without the `signrpc` subserver, so the embedded
node can sign its transport announcement.

### Fixed

- Fixes release builds omitting the `signrpc` build tag, which left the embedded
  node serving a no-op `signrpc.Signer` so lokihub could not sign its transport
  announcement (`unknown service signrpc.Signer`); release builds now compile
  `signrpc` in. (#47)

## [v0.1.8-rc2]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing the dependency update below, stay on `v0.1.7`.

Moves every Flokicoin library to its latest release candidate.

### Changed

- Updates `flnd` to v0.2.6-rc.1 and `go-flokicoin` to v0.26.4-rc.1, taking the
  latest Flokicoin libraries. (#45)

### Security

- Builds with Go 1.26.10 and `golang.org/x/net` v0.60.0, clearing twelve
  reachable stdlib and `x/net` advisories (GO-2026-6599 through GO-2026-6809)
  that govulncheck reported. (#45)

## [v0.1.8-rc1]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing the dependency update below, stay on `v0.1.7`.

Moves every Flokicoin library to its current release. These are large jumps —
the node, wallet and Lightning layers all move together — so this is a
candidate rather than a stable build even though nothing needed code changes.

### Changed

- `go-flokicoin` 0.25.13-alpha -> **0.26.3**
- `flnd` 0.1.21-beta -> **0.2.4**
- `walletd` 0.1.8-beta -> **0.2.2** (indirect)
- `flokicoin-neutrino` 0.16.6-beta -> **0.17.2** (indirect)
- `lightning-onion` 1.0.1-alpha -> **1.0.4** (indirect)
- Built with Go 1.26.8, up from the previous toolchain. The 1.26.5 standard
  library carried four reachable vulnerabilities (GO-2026-6218, GO-2026-6090,
  GO-2026-5972, GO-2026-5026), all fixed in 1.26.6.

Those library versions also carry the version-reporting fix: `lokid` and `flnd`
previously reported versions unrelated to what was released.

### Security

- **GO-2026-6443**, a remotely triggerable server panic in
  `google.golang.org/grpc`, was reachable here once flnd moved to 0.2.x. grpc
  is pinned to **v1.83.2**, which the advisory does not cover, and
  `govulncheck` now reports no reachable findings at all.

  This repo's own `go.mod` had recorded grpc v1.83.2 before, and picked up
  v1.84.0 only as a side effect of the dependency update -- so the pin restores
  what it already had. flnd 0.2.4 carries the same pin; both were needed,
  because MVS takes the highest requirement in the graph and this module's own
  line was the higher one.

### Please test

- Start the node and let it sync from cold, then confirm the wallet unlocks and
  stays unlocked.
- Open a Lightning channel and settle a payment, since the Lightning stack
  (`flnd`, `lightning-onion`) moved a full minor version.
- Confirm Settings -> About reports `v0.1.8-rc1`.

Report back on the pull request or the issue tracker.

## [v0.1.7]

First stable build of the 0.1.7 line, consolidating everything from `v0.1.7-rc1`
through `v0.1.7-rc4`.

### Bug Fixes

- Fixed the node silently relocking the wallet, or getting stuck on "Connecting to
  chain..." indefinitely with no way back except a manual stop + unlock, after the host
  machine's internet connection dropped and came back.
- Fixed a false "new version available" prompt that pointed at an older release.
- Fixed the Settings gear icon staying hidden while the node was starting up or syncing.
  It now shows as soon as the node service is running, instead of waiting for a full sync.
- Fixed the Settings gear sometimes not responding to clicks, occluded by an overlapping
  header element.
- The Macaroon/TLS-certificate hex value in Settings -> Network now shows "Available once
  unlocked" while the wallet is locked or starting, instead of a bare "--" that looked
  like a genuinely empty field.

### Changes

- The version number is no longer shown on the home page / top bar. It is still under
  Settings -> About.
- **macOS**: the title bar is hidden and content fills the whole window, matching modern
  desktop apps -- the native close/minimize/zoom buttons stay in the top-left corner.
- **Windows**: native window chrome is replaced with a custom minimize/close button pair
  in the top-right corner. Linux is unchanged.

The window-chrome changes above were introduced in `v0.1.7-rc3` and went through the
rc3/rc4 cycle, which is where the Settings-gear fixes above came from.

## [v0.1.7-rc4]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing these fixes, stay on the latest stable release.

Replaces `v0.1.7-rc3`.

### Bug Fixes

- Fixed the Settings gear icon staying hidden while the node was starting up or syncing.
  It now shows as soon as the node service is running, instead of waiting for a full sync.
- Fixed the Settings gear sometimes not responding to clicks, occluded by an overlapping
  header element.
- The Macaroon/TLS-certificate hex value in Settings → Network now shows "Available once
  unlocked" while the wallet is locked or starting, instead of a bare "—" that looked like
  a genuinely empty field.

### Please test

- Launch the app and confirm the Settings gear is visible and clickable in the header
  while the node is still starting/syncing, not only once it reaches "ready".
- Open Settings → Network while the wallet is locked/starting and confirm the Macaroon/TLS
  hex fields show "Available once unlocked", then confirm they populate normally once
  unlocked.

Report back on the PR or issue tracker.

## [v0.1.7-rc3]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing something below, stay on the latest stable release.

Replaces `v0.1.7-rc2`. Contains an **unverified visual/interaction change** — please read
"Please test" below before reporting other issues.

### Changes

- Version number removed from the home page / top bar. It's still shown under
  Settings → About.
- **macOS**: the title bar is now hidden and content fills the whole window, matching
  modern desktop apps — the native close/minimize/zoom buttons stay in the top-left corner.
- **Windows**: native window chrome is replaced with a custom minimize/close button pair
  in the top-right corner, same idea. (Linux is unchanged.)

### Please test — this build was not verified on real hardware

The window-chrome change above was built and compiled in an environment with no macOS or
Windows machine available, so it has **not** been visually confirmed. On macOS or Windows,
please check:
- The window can still be moved by clicking and dragging empty space near the top.
- **macOS**: the traffic-light buttons are visible, positioned normally, and close hides
  the app to the tray (not quits it) unless you use the tray menu's Quit.
- **Windows**: the minimize/close buttons in the top-right work, and there's no leftover/
  double window chrome.

Report anything that looks or behaves wrong on the PR or issue tracker.

## [v0.1.7-rc2]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing this fix, stay on the latest stable release.

Replaces `v0.1.7-rc1`, which shipped with two display bugs (see Bug Fixes below) — if you
installed rc1, please switch to this build.

### Bug Fixes

- Fixed the node silently relocking the wallet, or getting stuck on "Connecting to chain…"
  indefinitely with no way back except a manual stop + unlock, after the host machine's
  internet connection dropped and came back.
- Fixed the in-app version showing "v0.1.7" instead of the full "v0.1.7-rc2".
- Fixed a false "new version available" prompt pointing at an older stable release while
  already running this RC.

### Please test

Unplug/reconnect (or toggle Wi-Fi/networking off and on) while the node is syncing or
active, and confirm it recovers on its own. Report back on the PR or issue tracker.

## [v0.1.7-rc1]

⚠️ **Release candidate — for testing only, not the recommended build.** If you're not
specifically testing this fix, stay on the latest stable release.

### Bug Fixes

- Fixed the node silently relocking the wallet, or getting stuck on "Connecting to chain…"
  indefinitely with no way back except a manual stop + unlock, after the host machine's
  internet connection dropped and came back.

### Please test

Unplug/reconnect (or toggle Wi-Fi/networking off and on) while the node is syncing or
active, and confirm it recovers on its own. Report back on the PR or issue tracker.

## [v0.1.6]

### Improvements

- **Logs while starting** — A "View logs" link on the syncing and error screens opens a full-screen live log panel. Previously the log viewer was only reachable from Settings, which is hidden until the node is fully running.
- **Escape hatches on the sync screen** — The "Connecting to chain…" screen now offers "Stop node" / "Power off" actions, and surfaces a "taking longer than expected" hint after 45s with no progress, instead of being a dead end.
- **Open data folder** — A folder action on the home screen, the node overview, and each row of the existing-nodes list opens the node's data directory in the OS file manager.

### Bug Fixes

- Fixed the app getting permanently stuck on "Connecting to chain… 0.0%" when the daemon failed to start — it now shows the actual error with a working Retry.
- Fixed Retry / power-on after a crash silently doing nothing: a leaked process-wide signal interceptor made the restart hang without ever starting a new daemon.
- Fixed a brief "Node Error" flash when powering the node back on after a deliberate Power off (stale event from the previous daemon).

### Infrastructure

- Aligned the Wails CLI (`v2.12.0`) with the library version across CI, the `justfile`, and the README.
- `just stop` now shuts the node down gracefully before force-killing, so its RPC/P2P ports are released cleanly and can't be held open by a parent process.
- Removed stray `npm` / `i` frontend dependencies; pending major upgrades tracked in `docs/DEPENDENCIES.md`.

## [v0.1.5]

### Improvements

- **Neutrino Recovery** — The app now detects a corrupted neutrino header cache (e.g. after an unclean shutdown) and can automatically recover by purging the regenerable cache files and restarting. The UI shows a distinct "tap to recover" prompt and a "Recovering…" spinner during this process, instead of the generic restart flow.
- **Sync Stall Detection** — The daemon now tracks sync progress and automatically restarts if it detects the sync has stalled.
- **Chain Tip Accuracy** — The best header timestamp is now cached and pushed on every block event, so the chain-tip age shown in the UI stays accurate without extra polling.

### Bug Fixes

- Fixed the tray icon not restoring the window when clicked while the app was running in the background.
- App shutdown now runs node service teardown in the background so quitting the app is more reliable and no longer risks hanging.

### Infrastructure

- Migrated CI/CD from self-hosted runners to GitHub-hosted runners (including free arm64 Linux builds) across all four platform workflows.
- Added a PR-gate CI workflow (build/vet/test, golangci-lint, security baseline) and cleared the full golangci-lint backlog.
- Added a single `build-all.yaml` workflow to build Linux, macOS, and Windows together.

## [v0.1.4]

### Improvements

- **Sync Reliability** — Added a gRPC staleness watchdog that re-polls sync status if no blocks are received for 5 minutes. This ensures the UI accurately reflects chain state even if peers are lost.
- **Connection Stability** — Implemented gRPC keepalives to better detect and recover from broken network connections between the app and the flnd daemon.
- **Chain Health Visibility** — The overview tab now displays the time since the last block was received, highlighting it in amber if the chain appears stale (>15 mins).

### Bug Fixes

- Fixed an issue where the node could appear "Synced" while actually being stuck due to peer loss.

## [v0.1.3]

### Improvements

- **Update indicator** — The `?` icon turns amber with a dot badge when a newer version is available. Tooltip shows the available version; clicking opens the download page.
- **Download link** — Update button and header icon now point to `docs.flokicoin.org/wallets/lokinode/`.
- **Semver comparison** — Version check uses proper major/minor/patch comparison instead of string equality.

### Bug Fixes

- **GitHub API URL** — Version fetch was querying `ohstr/lokinode`; corrected to `flokiorg/lokinode`.

## [v0.1.2]

### New Features

- **SegWit / Taproot address type selector** — The Receive screen now shows a SegWit / Taproot toggle. The selection is persisted per node via a new `GET /api/wallet/address/preference` and `PATCH /api/wallet/address/preference` API, so the preferred type survives restarts. Address retrieval uses FLND's `UNUSED_*` address types, meaning the app always displays the last unused address for the selected type without advancing the derivation index on every view.

- **Japanese and Korean UI translations** — Lokinode now ships with full Japanese (日本語) and Korean (한국어) translations, bringing the supported language count to six.

### Improvements

- **Send form fully internationalized** — The "Calculating…" spinner label and inline validation messages ("Amount exceeds your balance", "Amount too high — leave room for the fee") are now translated through the i18n system instead of being hardcoded English strings.

### Bug Fixes

- **Request body limit raised to 4 MB** — The API request-body cap was raised from 64 KB to 4 MB. PSBTs grow by roughly 800 bytes per input when hex-encoded, so wallets with many small UTXOs could silently fail the `/send/finalize-psbt` call under the old limit.

- **Transaction list layout on narrow screens** — Added `min-w-0`, `shrink-0`, and `whitespace-nowrap` guards to the transaction row so the hash, date, and amount columns no longer overflow or collapse on narrower windows. The copy-to-clipboard button now starts fully transparent (`opacity-0`) and fades in on row hover, matching the external-link icon behaviour.

## [v0.1.1]

### Bug Fixes

- **Sync progress updates in real-time** — The progress bar, block count, and last-block timestamp now refresh live during blockchain and wallet sync without requiring the window to lose and regain focus. SSE events now carry `mempoolHeight` and `bestHeaderTimestamp` alongside the existing `blockHeight`, so the UI stays current on every daemon tick (~5 s polling + per-block updates) with no extra REST calls.

- **Stop node shows full stopping animation** — Confirming "Stop Node" now immediately displays the full-screen stopping overlay (spinner + "Stopping…" label) instead of a brief label flicker. The overlay persists through the navigation back to the home screen and dismisses automatically once the daemon has fully exited, with a 10-second safety fallback.

- **Windows tray menu now appears reliably** — Right-clicking the system tray icon on Windows intermittently showed nothing. The root cause was Go's async goroutine preemption migrating the tray's Windows message pump to a different OS thread, breaking Win32's thread-affinity requirement for `GetMessage` and `TrackPopupMenu`. The tray goroutine is now pinned to a single OS thread for its entire lifetime.

## [v0.1.0]

Initial release of Lokinode.

### Features

- **Node Management**: Start, stop, and monitor your Lokinode daemon.
- **Wallet Support**: Basic wallet operations including balance checks and transaction history.
- **Wails-based UI**: A modern desktop interface built with React and Tailwind CSS.
- **Cross-Platform**: Support for Linux, macOS, and Windows.
