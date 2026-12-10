#!/bin/bash
# Confirms all three layers of the send block are still in place.
# Run after any `git pull` or upstream merge. Exits non-zero if any layer is gone.
cd "$(dirname "$0")/.." || exit 1
fail=0
check() { if eval "$2"; then echo "  ok    $1"; else echo "  FAIL  $1"; fail=1; fi; }

echo "Read-only check:"
check "MCP server: no send tools registered" \
  '! grep -B1 -E "^def send_(message|file|audio_message)\(" whatsapp-mcp-server/main.py | grep -q "@mcp.tool"'
check "Bridge: /api/send endpoint refuses every request" \
  'grep -q "Sending is disabled in this read-only build" whatsapp-bridge/main.go'
check "Bridge: REST API bound to 127.0.0.1 only" \
  'grep -q "\"127.0.0.1:%d\"" whatsapp-bridge/main.go'

[ $fail -eq 0 ] && echo "All three layers intact." || echo "Send block is BROKEN. Do not run the bridge until it is fixed."
exit $fail
