#!/usr/bin/env python3
"""WYZEN CYBER OPS desktop endpoint agent. Read-only local inventory; stdlib only."""
import argparse
import hashlib
import json
import os
import platform
import shutil
import socket
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

def sha256_file(path: str) -> dict:
    p = Path(path).expanduser().resolve(strict=True)
    if not p.is_file():
        raise ValueError("The selected path is not a regular file.")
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
    rows = []
    for line in output.splitlines():
        if "LISTEN" in line.upper():
            rows.append(line.strip())
    return {"available": True, "command": command[0], "entries": rows}

def inventory():
    host = socket.gethostname()
    try:
        addresses = sorted({item[4][0] for item in socket.getaddrinfo(host, None) if item[4]})
    except socket.gaierror:
        addresses = []
    if sys.platform.startswith("linux"):
        listeners = {"available": True, "entries": _linux_listeners()}
    else:
        listeners = _command_listeners()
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

def main():
    parser = argparse.ArgumentParser(description="WYZEN CYBER OPS read-only desktop endpoint agent")
    sub = parser.add_subparsers(dest="action", required=True)
    sub.add_parser("inventory", help="Collect local OS, address and listening TCP socket inventory")
    file_parser = sub.add_parser("hash", help="Calculate SHA-256 for a selected local file")
    file_parser.add_argument("path")
    args = parser.parse_args()
    result = inventory() if args.action == "inventory" else {
        "schema": "wyzen.cyberops.filehash.v1",
        "operation": "local_file_integrity",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        **sha256_file(args.path),
    }
    encoded = json.dumps(result, indent=2, ensure_ascii=False, sort_keys=True)
    print(encoded)
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError) as error:
        print(json.dumps({"ok": False, "error": str(error)}), file=sys.stderr)
        raise SystemExit(2)
