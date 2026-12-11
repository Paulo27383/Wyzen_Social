# WYZEN CYBER OPS Desktop Agent

Read-only, dependency-free Python 3 companion for a computer you own or are authorized to administer.

## Local commands

    python3 wyzen_cyber_agent.py inventory
    python3 wyzen_cyber_agent.py hash ./file-to-check.bin

## Authenticated TLS API

Generate a certificate and private key using your organization's certificate authority or a trusted internal PKI. Do not expose a self-signed certificate without independently verifying its fingerprint on the client.

Set a long random token (at least 32 characters) in the environment variable `WYZEN_CYBER_TOKEN`, then run:

    python3 wyzen_cyber_agent.py serve --cert agent-cert.pem --key agent-key.pem --allowed-root ./approved-evidence

The API binds to 127.0.0.1 by default. To bind on a private LAN interface, specify the exact private interface address and acknowledge the exposure:

    python3 wyzen_cyber_agent.py serve --bind 192.168.1.20 --acknowledge-lan --cert agent-cert.pem --key agent-key.pem --allowed-root ./approved-evidence

Requests:
- `GET /health` — service health (no sensitive inventory).
- `POST /v1/inventory` — local OS, local addresses and listening TCP sockets.
- `POST /v1/file-hash` — SHA-256 of a file within the configured allowed root.

Authenticated POST requests require `Authorization: Bearer <token>` and JSON bodies. The file-hash endpoint is disabled outside the configured allowed root when `--allowed-root` is set. The API has no command execution, shell, remote scanning, file download, or configuration mutation endpoint.

**TLS client verification is mandatory.** The Android app now has a manual remote-inventory client: enter the HTTPS endpoint, bearer token and public CA certificate (PEM). The token is held only in memory and is not saved. The client trusts the supplied CA and checks the server name; it does not disable TLS validation. Use a certificate whose SAN matches the endpoint hostname or IP. Godot 4.3 HTTPClient does not provide certificate pinning or revocation checking, so verify the CA out-of-band and prefer short-lived certificates.

## Safety
- No remote computer is contacted by local inventory.
- No exploitation, credential attacks, stealth, persistence or arbitrary command execution.
- Only run on computers you own or are explicitly authorized to administer.
- Keep the token secret and do not commit it or the private key.


## Cross-platform startup

Use `start-agent.ps1` (Windows PowerShell) or `start-agent.sh` (Linux/macOS). Both default to loopback. To permit the phone to connect over your private LAN or VPN, set WYZEN_CYBER_BIND to the computer private/VPN IP and explicitly set WYZEN_CYBER_ACKNOWLEDGE_LAN=1. Never bind to a public interface. The certificate SAN must match the address entered in the app. The launchers require a 32+ character WYZEN_CYBER_TOKEN and restrict file hashing to WyzenCyberEvidence by default. Configure WYZEN_CYBER_CERT, WYZEN_CYBER_KEY, WYZEN_CYBER_ALLOWED_ROOT, WYZEN_CYBER_BIND and (only when needed) WYZEN_CYBER_ACKNOWLEDGE_LAN. Requests and authentication failures are recorded in WyzenCyberEvidence/agent-audit.jsonl. Keep the agent process running; the current launcher does not yet install a background service or auto-start at boot.
