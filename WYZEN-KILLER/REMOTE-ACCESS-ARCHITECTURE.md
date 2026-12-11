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

The agent defaults to loopback. For direct private-LAN or VPN access, the owner may explicitly bind it to the computer private/VPN IP using WYZEN_CYBER_BIND plus WYZEN_CYBER_ACKNOWLEDGE_LAN=1; restrict that interface with the host firewall and VPN ACLs. The phone must be enrolled in the same owner-controlled VPN for away-from-home access. Do not port-forward 8765 or expose the agent to the public Internet.

## What is implemented in source (build and device testing pending)
- Cross-platform Python 3 agent (Windows, Linux, macOS) detects the actual OS.
- Local read-only inventory and SHA-256 file integrity.
- Authenticated TLS API with fixed endpoints and optional allowed-root restriction.
- Loopback-first launch scripts for Windows PowerShell and Linux/macOS, with explicit opt-in for a private/VPN interface.
- Android controller client for desktop inventory/file-hash API using a pasted CA certificate and bearer token.
- Android-to-Android read-only inventory client in the Cyber Ops UI. It uses HTTPS GET `/v1/mobile/inventory`, the target phone's exact self-signed certificate and its 256-bit bearer token.
- Standalone Android agent app with visible start/stop controls, persistent foreground notification, Android Keystore-encrypted token, TLS server certificate and audit log.
- Audit JSONL entries for agent health checks, successful authenticated requests and rejected authentication/requests.

## Not yet implemented / limits
- Mobile pairing is manual: target IP, token and public certificate must be copied into the controller. No QR enrollment or automatic device discovery.
- Android-to-Android currently exposes only basic, read-only diagnostics. It does not provide remote screen, touch/mouse, keyboard, messages, contacts, location, camera, microphone, app list, or arbitrary file access.
- No remote desktop video, mouse/keyboard control, file transfer, shell or process control.
- VPN enrollment and account setup happen outside the app; no VPN credentials are embedded.
- The agent must be running on the computer. Launch-at-boot/background service installation is not yet included.
- No APK or build should be described as tested until the Codemagic/Godot build completes and the client is tested against a real authorized computer.

## Setup — computer

Requirements: Python 3.10+; OpenSSL or an organization-issued certificate; a random token of at least 32 characters.

1. Create a certificate trusted by the phone/app. Prefer a certificate from a trusted CA or an owner-controlled private CA. Never copy a private key to the phone.
2. Set `WYZEN_CYBER_TOKEN` in the computer's environment. Generate a unique random secret; do not reuse passwords or commit it.
3. Run the platform launcher:
   - Windows: `powershell -ExecutionPolicy Bypass -File .\start-agent.ps1`
   - Linux/macOS: `chmod +x start-agent.sh && ./start-agent.sh`
4. The agent binds to 127.0.0.1:8765 by default. For same-Wi-Fi access, set WYZEN_CYBER_BIND to the computer private LAN IP and WYZEN_CYBER_ACKNOWLEDGE_LAN=1. For away-from-home access, enroll both devices in the same private VPN and bind only to the computer VPN IP. Keep the host firewall and VPN ACL restricted to your phone.
5. Enter https://<private-or-vpn-ip>:8765 in the Android app, paste the bearer token and public CA certificate PEM. The server certificate SAN must match the IP or DNS name.
6. Keep the agent process running. With this prior setup, authenticated inventory requests do not need someone at the computer to approve each request. Stop the agent or rotate its token to revoke access immediately.

## Security model
- Explicit owner authorization and device enrollment are required.
- TLS certificate validation is mandatory; a fingerprint/CA must be verified out-of-band before pairing.
- The current token is entered manually and remains in memory only; it is not written to disk, source code, logs or reports.
- The app provides a clear-session control; revoke by stopping the agent or rotating its token.
- The API remains read-only and writes an audit trail for requests.
- The current API is read-only. No arbitrary shell or command endpoint is permitted.
- Do not expose the agent to the public Internet, disable TLS verification, or scan networks outside the authorized private scope.

## Implementation sequence
1. Desktop agent installation and secure private-network reachability.
2. Android secure manual connection: endpoint, CA verification and bearer token (implemented).
3. Desktop read-only inventory/file hash and Android-to-Android read-only diagnostics are implemented in source; build and real-device validation are pending.
4. Optional remote screen support only through Android MediaProjection and a mature remote-desktop protocol, with visible OS consent for every capture session. Android does not permit bypassing that system consent.
5. Additional areas: system health, network diagnostics, log review, APK inspection, offline PCAP and evidence case management.

## Validation checklist
- Verify agent health locally over HTTPS.
- Verify unauthenticated POST returns 401.
- Verify authenticated inventory returns the correct OS and hostname.
- Verify file hashing outside the configured allowed root is rejected.
- Verify the same endpoints are reachable through the private VPN proxy from an enrolled phone.
- Verify the phone rejects an untrusted or changed certificate.
- Verify disconnect/revocation prevents further requests.
