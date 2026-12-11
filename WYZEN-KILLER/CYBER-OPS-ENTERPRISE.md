# WYZEN CYBER OPS — Enterprise foundation

Android-first security operations console, with read-only desktop endpoint tooling.

## Android console: executable modules
1. File integrity: select a local file and calculate SHA-256 and byte size.
2. URL heuristic review: local lexical indicators; it does not fetch or certify a URL.
3. Private IPv4 TCP check: explicit target, mandatory authorization checkbox, RFC1918-only addresses, fixed low-impact port list, no exploitation or brute force.
4. Evidence reports: save JSON results in the app user://cyber_ops/reports directory.

## Desktop endpoint agent
Location: `desktop-agent/wyzen_cyber_agent.py`

- Read-only host inventory: OS, hostname, locally resolved addresses and listening TCP sockets.
- Local file SHA-256.
- Optional authenticated TLS API with fixed endpoints: `POST /v1/inventory` and `POST /v1/file-hash`.
- Bearer secret must be at least 32 characters and is read from `WYZEN_CYBER_TOKEN`.
- TLS 1.2 minimum. Loopback bind is the default; binding to a LAN address requires an explicit acknowledgement.
- Optional permitted root constrains remote file hashing.
- No shell, arbitrary command execution, file download, process termination or remote scanning.

## Android-to-Android remote diagnostics

The separate Android agent project is at `WYZEN-MOBILE-REMOTE/`. It starts only after the device owner presses **INICIAR AGENTE VISÍVEL**, binds to an IP actually assigned to that phone on a private LAN/VPN, and displays a persistent foreground-service notification.

- HTTPS/TLS 1.2+ with a device-specific self-signed certificate and random 256-bit bearer token.
- Token is encrypted with an Android Keystore AES-GCM key; the private TLS key remains in the app's private internal storage.
- The controller UI in `scripts/cyber_ops_ui.gd` has an Android-to-Android inventory action. It requires the destination IP, token and exact public certificate copied from the target agent.
- Returns basic device diagnostics: manufacturer/model, Android release/API, uptime, battery percentage and free internal storage.
- Requests are authenticated and written to an app-private JSONL audit file. The target device must keep its foreground agent running.
- Stop the agent or rotate its token to revoke access. Both devices must be on the same private LAN or owner-managed VPN; no public port forwarding.

This is remote **read-only diagnostics**, not remote control. It does not expose contacts, messages, location, microphone, camera, installed-app lists, arbitrary files, screen, or touch input. Android requires its own visible system consent for screen capture and other protected capabilities.

The mobile agent APK is built by the root Codemagic workflow and by the GitHub Actions validation workflow. Do not call it tested until those jobs pass and a real two-phone HTTPS test succeeds.

## Offline PCAP analyzer
Location: `desktop-agent/pcap_analyzer.py`

- Parses classic PCAP v2, Ethernet, IPv4 TCP/UDP metadata and DNS query names.
- Summarizes protocol counts, endpoint flows and conversations.
- Reads offline only; does not transmit packets or retain payload contents.
- Limits capture size to 512 MiB and packet count to 2 million.
- PCAPNG, IPv6 and non-Ethernet link types are not supported in this initial version.

## Open the console
The main game exposes the Cyber Ops console with the C key and an on-screen control. Standalone scene: `res://scenes/cyber_ops.tscn`.

## Next enterprise milestones
- Android-to-agent pairing with certificate pinning and enrollment/revocation.
- APK static inspection (manifest, permissions, signing certificate and package metadata).
- Vulnerability assessment using pinned advisory feeds and version/configuration evidence.
- Threat intelligence correlation, incident case management and audit trail.
- Exportable, tamper-evident evidence bundles.

## Security boundaries
- No public-IP scanning in the mobile module.
- No exploitation, credential attacks, persistence, stealth, lateral movement or data extraction.
- Remote operations require explicit enrollment and asset-owner scope.
- URL results are indicators, not a verdict.
- Android sandbox prevents inspection of arbitrary private data in other apps.

## Android application build
The root `codemagic.yaml` builds three separate Android Release APKs in one Codemagic run:
- `WYZEN-KILLER-Release.apk` — the game.
- `WYZEN-CYBER-OPS-Release.apk` — standalone app launching `scenes/cyber_ops.tscn`.
- `WYZEN-MOBILE-AGENT-Release.apk` — Android device agent for authenticated read-only diagnostics.

Godot 4.3 Android export includes Internet permission for authorized local-network checks. The APKs are not verified until a Codemagic build completes and both artifacts are present. The signing key is currently generated temporarily per build; configure a persistent keystore in Codemagic before distributing updates that must install over an existing version.


## Remote access architecture update

Cross-platform launchers and the secure local-agent/VPN architecture are documented in [REMOTE-ACCESS-ARCHITECTURE.md](REMOTE-ACCESS-ARCHITECTURE.md). Windows, Linux and macOS are detected at runtime. Same-LAN and away-from-home reachability are designed around a private VPN; the agent remains loopback-bound and is not exposed through router port forwarding.

**Important implementation boundary:** Android pairing, certificate pinning, remote API calls, screen streaming and mouse/keyboard control are not yet implemented or verified. The current Android APK must not be represented as already controlling a computer. The next code milestone is the Android enrollment/client flow, followed by consent-based remote desktop using a mature protocol.
