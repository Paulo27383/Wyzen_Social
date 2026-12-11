#!/usr/bin/env python3
"""WYZEN CYBER OPS desktop agent: read-only local inventory and authenticated TLS API."""
import argparse
import hashlib
import ipaddress
import hmac
import json
import os
import platform
import shutil
import socket
import ssl
import subprocess
import sys
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

MAX_BODY = 4096

def sha256_file(path: str, allowed_root: str | None = None) -> dict:
    p = Path(path).expanduser().resolve(strict=True)
    if not p.is_file():
        raise ValueError("The selected path is not a regular file.")
    if allowed_root:
        root = Path(allowed_root).expanduser().resolve(strict=True)
        if not p.is_relative_to(root):
            raise ValueError("File is outside the configured permitted root.")
    digest = hashlib.sha256()
    size = 0
    with p.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            size += len(chunk)
            digest.update(chunk)
    return {"file": p.name, "size_bytes": size, "sha256": digest.hexdigest()}

def _linux_listeners():
    found = []
    for name in ("/proc/net/tcp", "/proc/net/tcp6"):
        try:
            lines = Path(name).read_text(encoding="ascii").splitlines()[1:]
        except OSError:
            continue
        for line in lines:
            fields = line.split()
            if len(fields) > 3 and fields[3] == "0A":
                address, port = fields[1].split(":")
                found.append({"table": Path(name).name, "local_address_hex": address, "port": int(port, 16), "state": "LISTEN"})
    return found

def _command_listeners():
    if sys.platform.startswith("win"):
        command = ["netstat", "-ano", "-p", "tcp"]
    elif shutil.which("lsof"):
        command = ["lsof", "-nP", "-iTCP", "-sTCP:LISTEN"]
    elif shutil.which("netstat"):
        command = ["netstat", "-lnt"]
    else:
        return {"available": False, "reason": "No supported local socket inspection command found."}
    try:
        output = subprocess.run(command, capture_output=True, text=True, timeout=8, check=False).stdout
    except (OSError, subprocess.TimeoutExpired) as exc:
        return {"available": False, "reason": str(exc)}
    return {"available": True, "command": command[0], "entries": [line.strip() for line in output.splitlines() if "LISTEN" in line.upper()]}

def inventory():
    host = socket.gethostname()
    try:
        addresses = sorted({item[4][0] for item in socket.getaddrinfo(host, None) if item[4]})
    except socket.gaierror:
        addresses = []
    listeners = {"available": True, "entries": _linux_listeners()} if sys.platform.startswith("linux") else _command_listeners()
    return {
        "schema": "wyzen.cyberops.endpoint.v1",
        "operation": "local_read_only_inventory",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "hostname": host,
        "platform": platform.platform(),
        "python": platform.python_version(),
        "local_addresses": addresses,
        "listening_tcp_sockets": listeners,
        "scope": "This computer only; no remote host was contacted.",
    }

class AgentHandler(BaseHTTPRequestHandler):
    server_version = "WyzenCyberAgent/1.0"
    def log_message(self, fmt, *args):
        sys.stderr.write("[agent] " + (fmt % args) + "\n")
    def _send(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)
    def _audit(self, route, outcome):
        try:
            configured_root = getattr(self.server, "allowed_root", None)
            root = Path(configured_root).expanduser() if configured_root else (Path.home() / "WyzenCyberEvidence")
            root.mkdir(mode=0o700, parents=True, exist_ok=True)
            record = {
                "timestamp_utc": datetime.now(timezone.utc).isoformat(),
                "peer": self.client_address[0],
                "method": self.command,
                "route": route,
                "outcome": outcome,
            }
            audit_path = root / "agent-audit.jsonl"
            with audit_path.open("a", encoding="utf-8") as stream:
                stream.write(json.dumps(record, ensure_ascii=False) + "\n")
            if os.name != "nt":
                os.chmod(audit_path, 0o600)
        except OSError as exc:
            sys.stderr.write("[agent] audit log failure: " + str(exc) + "\n")

    def _authorized(self):
        supplied = self.headers.get("Authorization", "")
        expected = "Bearer " + self.server.api_token
        return hmac.compare_digest(supplied.encode("utf-8"), expected.encode("utf-8"))
    def do_GET(self):
        if urlparse(self.path).path == "/health":
            self._audit("/health", "health_check")
            return self._send(200, {"ok": True, "service": "wyzen-cyber-agent", "tls": True})
        return self._send(404, {"ok": False, "error": "Not found"})
    def do_POST(self):
        route = urlparse(self.path).path
        if not self._authorized():
            self._audit(route, "authentication_denied")
            return self._send(401, {"ok": False, "error": "Unauthorized"})
        if route not in ("/v1/inventory", "/v1/file-hash"):
            return self._send(404, {"ok": False, "error": "Not found"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if length < 0 or length > MAX_BODY:
                return self._send(413, {"ok": False, "error": "Request too large"})
            raw = self.rfile.read(length) if length else b"{}"
            data = json.loads(raw.decode("utf-8"))
            if not isinstance(data, dict):
                raise ValueError("JSON body must be an object")
            if route == "/v1/inventory":
                result = inventory()
            else:
                file_path = data.get("path")
                if not isinstance(file_path, str) or not file_path:
                    raise ValueError("A file path is required")
                result = {"schema": "wyzen.cyberops.filehash.v1", "operation": "local_file_integrity", "timestamp_utc": datetime.now(timezone.utc).isoformat(), **sha256_file(file_path, self.server.allowed_root)}
            self._audit(route, "success")
            return self._send(200, {"ok": True, "result": result})
        except (OSError, ValueError, UnicodeError, json.JSONDecodeError) as exc:
            self._audit(route, "request_rejected")
            return self._send(400, {"ok": False, "error": str(exc)})

def _is_allowed_bind(address: str) -> bool:
    try:
        ip = ipaddress.ip_address(address)
    except ValueError:
        return False
    if ip.is_loopback:
        return True
    if isinstance(ip, ipaddress.IPv4Address):
        return (
            ip in ipaddress.ip_network("10.0.0.0/8")
            or ip in ipaddress.ip_network("172.16.0.0/12")
            or ip in ipaddress.ip_network("192.168.0.0/16")
            or ip in ipaddress.ip_network("100.64.0.0/10")
        )
    return ip in ipaddress.ip_network("fc00::/7")

def serve(args):
    token = os.environ.get("WYZEN_CYBER_TOKEN", "")
    if len(token) < 32:
        raise ValueError("Set WYZEN_CYBER_TOKEN to a random secret of at least 32 characters.")
    if not _is_allowed_bind(args.bind):
        raise ValueError("Bind address must be loopback, RFC1918/ULA private, or an owner VPN address in 100.64.0.0/10.")
    if not ipaddress.ip_address(args.bind).is_loopback and not args.acknowledge_lan:
        raise ValueError("Non-loopback binding requires --acknowledge-lan and a trusted private network.")
    if args.port < 1024 or args.port > 65535:
        raise ValueError("Use an unprivileged TCP port from 1024 to 65535.")
    if not Path(args.cert).is_file() or not Path(args.key).is_file():
        raise ValueError("TLS certificate and private key files must exist.")
    server = ThreadingHTTPServer((args.bind, args.port), AgentHandler)
    server.api_token = token
    server.allowed_root = args.allowed_root
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.minimum_version = ssl.TLSVersion.TLSv1_2
    context.load_cert_chain(args.cert, args.key)
    server.socket = context.wrap_socket(server.socket, server_side=True)
    print("WYZEN CYBER OPS agent listening over TLS on %s:%s" % (args.bind, args.port))
    print("Endpoints: POST /v1/inventory, POST /v1/file-hash; GET /health")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()

def main():
    parser = argparse.ArgumentParser(description="WYZEN CYBER OPS read-only desktop endpoint agent")
    sub = parser.add_subparsers(dest="action", required=True)
    sub.add_parser("inventory", help="Collect local OS, address and listening TCP socket inventory")
    file_parser = sub.add_parser("hash", help="Calculate SHA-256 for a selected local file")
    file_parser.add_argument("path")
    server_parser = sub.add_parser("serve", help="Start authenticated TLS API for this computer")
    server_parser.add_argument("--bind", default="127.0.0.1")
    server_parser.add_argument("--port", type=int, default=8765)
    server_parser.add_argument("--cert", required=True, help="TLS certificate PEM")
    server_parser.add_argument("--key", required=True, help="TLS private key PEM")
    server_parser.add_argument("--allowed-root", help="Restrict remote file hashing to this directory")
    server_parser.add_argument("--acknowledge-lan", action="store_true", help="Required before binding beyond loopback")
    args = parser.parse_args()
    if args.action == "serve":
        serve(args)
        return 0
    result = inventory() if args.action == "inventory" else {
        "schema": "wyzen.cyberops.filehash.v1",
        "operation": "local_file_integrity",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        **sha256_file(args.path),
    }
    print(json.dumps(result, indent=2, ensure_ascii=False, sort_keys=True))
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError) as error:
        print(json.dumps({"ok": False, "error": str(error)}), file=sys.stderr)
        raise SystemExit(2)
