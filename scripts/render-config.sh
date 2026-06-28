#!/bin/bash
set -e

# render-config.sh — Generate openclaw.json from .env values
# Usage: ./scripts/render-config.sh

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$PROJECT_DIR/.env"
OUTPUT_FILE="$PROJECT_DIR/openclaw.json"

if [[ ! -f "$ENV_FILE" ]]; then
    echo "Error: .env not found at $ENV_FILE"
    echo "Copy .env.example to .env and fill in your real values first."
    exit 1
fi

# Source .env (export all vars). Strip CR so a Windows/CRLF-edited .env still works.
set -a
source <(sed 's/\r$//' "$ENV_FILE")
set +a

cat > "$OUTPUT_FILE" <<EOF
{
  "gateway": {
    "mode": "local",
    "auth": {
      "mode": "token",
      "token": "${GATEWAY_AUTH_TOKEN}"
    },
    "port": 18789,
    "bind": "loopback"
  },
  "tools": {
    "profile": "coding"
  },
  "meta": {
    "lastTouchedVersion": "2026.6.9",
    "lastTouchedAt": "2026-06-21T19:55:26.925Z"
  },
  "skills": {
    "entries": {
      "1password": { "enabled": false },
      "blogwatcher": { "enabled": false },
      "blucli": { "enabled": false },
      "camsnap": { "enabled": false },
      "clawhub": { "enabled": false },
      "coding-agent": { "enabled": false },
      "discord": { "enabled": false },
      "eightctl": { "enabled": false },
      "gemini": { "enabled": false },
      "gh-issues": { "enabled": false },
      "gifgrep": { "enabled": false },
      "github": { "enabled": false },
      "gog": { "enabled": false },
      "goplaces": { "enabled": false },
      "himalaya": { "enabled": false },
      "mcporter": { "enabled": false },
      "nano-pdf": { "enabled": false },
      "obsidian": { "enabled": false },
      "openai-whisper": { "enabled": false },
      "openai-whisper-api": { "enabled": true },
      "openhue": { "enabled": false },
      "oracle": { "enabled": false },
      "ordercli": { "enabled": false },
      "sag": { "enabled": false },
      "session-logs": { "enabled": false },
      "sherpa-onnx-tts": { "enabled": false },
      "slack": { "enabled": false },
      "songsee": { "enabled": false },
      "sonoscli": { "enabled": false },
      "spotify-player": { "enabled": false },
      "summarize": { "enabled": false },
      "trello": { "enabled": false },
      "video-frames": { "enabled": false },
      "voice-call": { "enabled": false },
      "wacli": { "enabled": false },
      "xurl": { "enabled": false }
    }
  },
  "wizard": {
    "lastRunAt": "2026-06-21T19:30:56.132Z",
    "lastRunVersion": "2026.6.9",
    "lastRunCommand": "doctor",
    "lastRunMode": "local"
  },
  "agents": {
    "defaults": {
      "models": {
        "openai/gpt-5.5": {},
        "openai/gpt-5.4-mini": {}
      },
      "model": {
        "primary": "openai/gpt-5.4-mini"
      }
    }
  },
  "models": {
    "providers": {
      "openai": {
        "baseUrl": "https://api.openai.com/v1",
        "auth": "api-key",
        "apiKey": "${OPENAI_API_KEY}",
        "api": "openai-completions"
      }
    },
    "mode": "merge"
  },
  "plugins": {
    "allow": ["codex", "openai", "memory-core"],
    "entries": {
      "codex": { "enabled": true },
      "memory-core": { "config": {} },
      "openai": { "enabled": true }
    },
    "bundledDiscovery": "compat"
  },
  "channels": {
    "telegram": {
      "botToken": "${TELEGRAM_BOT_TOKEN}",
      "enabled": true,
      "dmPolicy": "pairing"
    }
  },
  "commands": {
    "ownerAllowFrom": [
      "telegram:${TELEGRAM_OWNER_ID}"
    ]
  }
}
EOF

echo "openclaw.json rendered successfully at $OUTPUT_FILE"
