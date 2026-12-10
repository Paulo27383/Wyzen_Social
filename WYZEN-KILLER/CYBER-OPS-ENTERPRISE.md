# WYZEN CYBER OPS — Enterprise foundation

Standalone security operations area inside WYZEN KILLER. Android-first local console with a future optional authenticated desktop agent for authorized computers.

## Executable modules in this foundation
1. File integrity: select a local file and calculate SHA-256 and byte size.
2. URL heuristic review: local lexical indicators; it does not fetch or certify a URL.
3. Private IPv4 TCP check: explicit target, mandatory authorization checkbox, RFC1918-only addresses, fixed low-impact port list, no exploitation or brute force.
4. Evidence reports: save JSON results in the app user://cyber_ops/reports directory.

## Open the console
The main game exposes the Cyber Ops console with the C key and an on-screen control. Standalone scene: res://scenes/cyber_ops.tscn.

## Enterprise architecture roadmap
- Android UI and local execution engine.
- Evidence vault with timestamps, SHA-256, operation metadata and export.
- Desktop agent for authorized hosts, paired with one-time enrollment and mutual TLS.
- Asset inventory and explicit scope registry.
- Vulnerability assessment using pinned advisory feeds and version/configuration evidence.
- PCAP import and offline protocol analysis.
- Android APK static inspection: manifest, permissions, signing certificate and package metadata.
- Incident case management, audit log and reproducible reports.

## Security boundaries
- No public-IP port scanning in the mobile module.
- No exploitation, credential attacks, persistence, stealth, lateral movement or data extraction.
- Remote operations require explicit enrollment and asset-owner scope.
- URL results are indicators, not a verdict.
- Android sandbox prevents inspection of arbitrary private data in other apps.

## Build
Godot 4.3. Android export must include Android Internet permission for the private-network TCP check. The check only targets RFC1918 IPv4 addresses and requires explicit authorization.
