#!/bin/bash
# Install the read-only WhatsApp MCP on macOS and register it with Claude Desktop.
# Run from anywhere inside the cloned repo:  bash scripts/install.sh
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

echo "==> 1/5 Verifying the send block"
bash scripts/verify-readonly.sh

echo "==> 2/5 Checking dependencies"
command -v brew >/dev/null || { echo "Homebrew not found. Install it from https://brew.sh, then rerun."; exit 1; }
command -v go   >/dev/null || brew install go
command -v uv   >/dev/null || brew install uv
UV_PATH="$(command -v uv)"

echo "==> 3/5 Building the bridge"
cd "$REPO/whatsapp-bridge" && go build -o whatsapp-bridge . && cd "$REPO"

echo "==> 4/5 Registering 'whatsapp' with Claude Desktop (old config backed up as .bak)"
CONFIG="$HOME/Library/Application Support/Claude/claude_desktop_config.json"
mkdir -p "$(dirname "$CONFIG")"
python3 - "$CONFIG" "$UV_PATH" "$REPO/whatsapp-mcp-server" <<'PY'
import json, sys, pathlib, shutil
f = pathlib.Path(sys.argv[1])
d = json.loads(f.read_text()) if f.exists() and f.read_text().strip() else {}
if f.exists(): shutil.copy(f, str(f) + ".bak")
d.setdefault("mcpServers", {})["whatsapp"] = {
    "command": sys.argv[2],
    "args": ["--directory", sys.argv[3], "run", "main.py"],
}
f.write_text(json.dumps(d, indent=2))
print("    wrote", f)
PY

echo "==> 5/5 Done."
echo "    Start the bridge:   cd \"$REPO/whatsapp-bridge\" && ./whatsapp-bridge"
echo "    First run shows a QR code: WhatsApp > Settings > Linked Devices > Link a Device."
echo "    Then fully quit and reopen Claude Desktop."
