#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$SCRIPT_DIR/../state/discipline.sqlite"

usage() {
    echo "Usage: $0 --reminder-id <id> --reminder-type <type> [--timeout <minutes>] --follow-up <message>"
    echo "  reminder-type: water | walk | gym"
    echo "  timeout: minutes to wait before follow-up (default: 30)"
    exit 1
}

REMINDER_ID=""
REMINDER_TYPE=""
TIMEOUT=30
FOLLOW_UP=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --reminder-id) REMINDER_ID="$2"; shift 2 ;;
        --reminder-type) REMINDER_TYPE="$2"; shift 2 ;;
        --timeout) TIMEOUT="$2"; shift 2 ;;
        --follow-up) FOLLOW_UP="$2"; shift 2 ;;
        *) usage ;;
    esac
done

[[ -z "$REMINDER_ID" || -z "$REMINDER_TYPE" || -z "$FOLLOW_UP" ]] && usage

SENT_AT=$(date '+%Y-%m-%d %H:%M:%S')
REMINDER_DATE=$(date '+%Y-%m-%d')

FUP_SAFE=$(echo "$FOLLOW_UP" | sed "s/'/''/g")

sqlite3 "$DB_FILE" <<EOF
INSERT INTO reminder_timeouts (reminder_type, reminder_date, reminder_id, sent_at, timeout_minutes, follow_up_message)
VALUES ('$REMINDER_TYPE', '$REMINDER_DATE', '$REMINDER_ID', '$SENT_AT', $TIMEOUT, '$FUP_SAFE');
EOF

echo "Timeout set: $TIMEOUT min for $REMINDER_ID"
