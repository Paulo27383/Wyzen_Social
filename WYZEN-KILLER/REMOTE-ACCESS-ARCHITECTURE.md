# WYZEN CYBER OPS — Remote Access Architecture

## Goal
Manage a computer you own or are explicitly authorized to administer from the Android app, both on the same LAN and away from home. The computer OS is discovered by the desktop agent at runtime; Windows 10/11, Linux and macOS use the same Python 3 agent.

## Architecture

```
WYZEN CYBER OPS (Android)
   | HTTPS + bearer token + verified TLS
   | same Wi-Fi: private LAN address
   | away from Wi-Fi: private tailnet DNS/IP
   v
Desktop Agent (127.0.0.1:8765)
   | fixed, read-only API
   +-- GET  /health
   +-- POST /v1/inventory
   +-- POST /v1/file-hash (only within approved root)
```

The agent listens on loopback only. For remote access, an owner-managed VPN such as Tailscale or WireGuard provides private reachability. A VPN HTTPS proxy may forward to the loopback agent. Do not port-forward 8765 on the router or expose the agent directly to the public Internet. The VPN account must be controlled by the computer owner and the phone must be an enrolled device.

## What is implemented now
- Cross-platform Python 3 agent (Windows, Linux, macOS) detects the actual OS.
- Local read-only inventory and SHA-256 file integrity.
- Authenticated TLS API with fixed endpoints and optional allowed-root restriction.
- Loopback-first launch scripts for Windows PowerShell and Linux/macOS.
- Existing Android Cyber Ops modules remain available.

## What is not yet implemented
- The Android app does not yet perform agent enrollment, certificate pinning, or remote API calls.
- No remote desktop video, mouse/keyboard control, file transfer, shell, process control, or unattended control.
- VPN enrollment and account setup happen outside the app; no VPN credentials are embedded.
- No APK in this repository should be described as providing remote desktop until a tested client and consent flow exist.

## Setup — computer

Requirements: Python 3.10+; OpenSSL or an organization-issued certificate; a random token of at least 32 characters.

1. Create a certificate trusted by the phone/app. Prefer a certificate from a trusted CA or an owner-controlled private CA. Never copy a private key to the phone.
2. Set `WYZEN_CYBER_TOKEN` in the computer's environment. Generate a unique random secret; do not reuse passwords or commit it.
3. Run the platform launcher:
   - Windows: `powershell -ExecutionPolicy Bypass -File .\start-agent.ps1`
   - Linux/macOS: `chmod +x start-agent.sh && ./start-agent.sh`
4. The agent binds to `127.0.0.1:8765` by default.
5. For same-Wi-Fi access, a later app pairing flow must use a private LAN interface and verified TLS. Do not disable certificate checks.
6. For away-from-home access, install and enroll the phone and computer in the same private VPN. Configure the VPN's HTTPS proxy to forward to `http://127.0.0.1:8765`, retaining TLS verification on the phone. Keep access restricted to your own tailnet.

## Security model
- Explicit owner authorization and device enrollment are required.
- TLS certificate validation is mandatory; a fingerprint/CA must be verified out-of-band before pairing.
- Store tokens using Android Keystore in the eventual native integration; never in source code, logs, or exported reports.
- Show a visible connected-device identity and a disconnect/revoke control.
- Require user confirmation before every future state-changing operation; record audit events.
- The current API is read-only. No arbitrary shell or command endpoint is permitted.
- Do not expose the agent to the public Internet, disable TLS verification, or scan networks outside the authorized private scope.

## Implementation sequence
1. Desktop agent installation and secure private-network reachability.
2. Android pairing: QR/manual endpoint, one-time enrollment, certificate verification, token storage, revoke.
3. Read-only remote inventory and permitted-root file hashing.
4. Optional remote desktop via a mature protocol such as RDP/VNC over the private VPN, with an explicit consent prompt on the computer. Do not implement a custom screen-streaming/control protocol until the pairing and audit foundations are tested.
5. Additional areas: system health, network diagnostics, log review, APK inspection, offline PCAP and evidence case management.

## Validation checklist
- Verify agent health locally over HTTPS.
- Verify unauthenticated POST returns 401.
- Verify authenticated inventory returns the correct OS and hostname.
- Verify file hashing outside the configured allowed root is rejected.
- Verify the same endpoints are reachable through the private VPN proxy from an enrolled phone.
- Verify the phone rejects an untrusted or changed certificate.
- Verify disconnect/revocation prevents further requests.
