#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$SCRIPT_DIR/../state/discipline.sqlite"

# Load env vars if .env exists at project root
ENV_FILE="$SCRIPT_DIR/../../.env"
if [[ -f "$ENV_FILE" ]]; then
    # Strip CR so a Windows/CRLF-edited .env still works
    set -a
    source <(sed 's/\r$//' "$ENV_FILE")
    set +a
fi

DEFAULT_TARGET="${TELEGRAM_TARGET_ID:-6674189228}"

usage() {
    echo "Usage: $0 --message <text> [--target <chat_id>] [--delay <duration>] [--channel <channel>] [--reminder-id <id>] [--follow-up <text>]"
    echo "  delay: e.g., 30m, 1h, +1 hour (default: immediate / 'now')"
    echo "  target: default $DEFAULT_TARGET"
    exit 1
}

MESSAGE=""
TARGET="$DEFAULT_TARGET"
CHANNEL="telegram"
DELAY="now"
REMINDER_ID=""
FOLLOW_UP=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --message) MESSAGE="$2"; shift 2 ;;
        --target) TARGET="$2"; shift 2 ;;
        --delay) DELAY="$2"; shift 2 ;;
        --channel) CHANNEL="$2"; shift 2 ;;
        --reminder-id) REMINDER_ID="$2"; shift 2 ;;
        --follow-up) FOLLOW_UP="$2"; shift 2 ;;
        *) usage ;;
    esac
done

[[ -z "$MESSAGE" ]] && usage

# macOS (BSD) date vs GNU date
if date -v+0m >/dev/null 2>&1; then
    # BSD date (macOS)
    if [[ "$DELAY" == "now" ]]; then
        SCHEDULED_AT=$(date '+%Y-%m-%d %H:%M:%S')
    else
        SCHEDULED_AT=$(date -v+"$DELAY" '+%Y-%m-%d %H:%M:%S')
    fi
else
    # GNU date
    if [[ "$DELAY" == "now" ]]; then
        SCHEDULED_AT=$(date '+%Y-%m-%d %H:%M:%S')
    else
        SCHEDULED_AT=$(date -d "+$DELAY" '+%Y-%m-%d %H:%M:%S')
    fi
fi

# Escape single quotes for SQLite
MSG_SAFE=$(echo "$MESSAGE" | sed "s/'/''/g")
RID_SAFE=$(echo "$REMINDER_ID" | sed "s/'/''/g")
FUP_SAFE=$(echo "$FOLLOW_UP" | sed "s/'/''/g")

sqlite3 "$DB_FILE" <<EOF
INSERT INTO telegram_queue (message, target, channel, scheduled_at, reminder_id, follow_up_message)
VALUES ('$MSG_SAFE', '$TARGET', '$CHANNEL', '$SCHEDULED_AT', '$RID_SAFE', '$FUP_SAFE');
EOF

echo "Queued message for $SCHEDULED_AT (id: $(sqlite3 "$DB_FILE" 'SELECT last_insert_rowid();'))"
