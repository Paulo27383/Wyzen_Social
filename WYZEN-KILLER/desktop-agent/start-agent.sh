#!/usr/bin/env sh
# WYZEN CYBER OPS loopback launcher. Requires Python 3 and a trusted TLS cert.
set -eu
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
: "${WYZEN_CYBER_TOKEN:?Set WYZEN_CYBER_TOKEN to a unique random secret (32+ characters)}"
CERT="${WYZEN_CYBER_CERT:-$SCRIPT_DIR/agent-cert.pem}"
KEY="${WYZEN_CYBER_KEY:-$SCRIPT_DIR/agent-key.pem}"
ROOT="${WYZEN_CYBER_ALLOWED_ROOT:-$HOME/WyzenCyberEvidence}"
BIND="${WYZEN_CYBER_BIND:-127.0.0.1}"
ACK=""
if [ "$BIND" != "127.0.0.1" ] && [ "$BIND" != "::1" ]; then
  if [ "${WYZEN_CYBER_ACKNOWLEDGE_LAN:-0}" != "1" ]; then
    echo "Non-loopback bind requires WYZEN_CYBER_ACKNOWLEDGE_LAN=1 and a trusted private/VPN interface." >&2
    exit 2
  fi
  ACK="--acknowledge-lan"
fi
mkdir -p "$ROOT"
if [ ! -f "$CERT" ] || [ ! -f "$KEY" ]; then
  echo "TLS certificate/key not found. Set WYZEN_CYBER_CERT and WYZEN_CYBER_KEY." >&2
  exit 2
fi
exec python3 "$SCRIPT_DIR/wyzen_cyber_agent.py" serve --bind "$BIND" $ACK --port "${WYZEN_CYBER_PORT:-8765}" --cert "$CERT" --key "$KEY" --allowed-root "$ROOT"
