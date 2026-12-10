# WhatsApp MCP (read-only)

Lets Claude search, read and pull media from a personal WhatsApp account. It cannot send messages.

- `whatsapp-bridge/`: Go bridge that links to WhatsApp as a device and stores messages in a local SQLite database
- `whatsapp-mcp-server/`: Python MCP server that exposes 9 read-only tools to Claude
- `scripts/install.sh`: builds the bridge and registers the server with Claude Desktop
- `scripts/verify-readonly.sh`: confirms the three-layer send block is intact

Sending is blocked at three layers: no send tools are registered, `/api/send` returns 403, and the bridge only listens on `127.0.0.1`.

Install steps and rules for working in this repo are in [CLAUDE.md](CLAUDE.md).
