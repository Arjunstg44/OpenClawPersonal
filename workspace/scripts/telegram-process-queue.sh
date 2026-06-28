#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$SCRIPT_DIR/../state/discipline.sqlite"
NOW=$(date '+%Y-%m-%d %H:%M:%S')

# Load env vars if .env exists at project root
ENV_FILE="$SCRIPT_DIR/../../.env"
if [[ -f "$ENV_FILE" ]]; then
    # Strip CR so a Windows/CRLF-edited .env still works
    set -a
    source <(sed 's/\r$//' "$ENV_FILE")
    set +a
fi

TARGET="${TELEGRAM_TARGET_ID:-6674189228}"

# Ensure DB exists
if [[ ! -f "$DB_FILE" ]]; then
    echo "Database not found. Run init-discipline-db.sh first."
    exit 1
fi

# --- Process pending messages ---
PENDING=$(sqlite3 "$DB_FILE" <<EOF
SELECT id, message, target, channel FROM telegram_queue
WHERE status = 'pending' AND scheduled_at <= '$NOW'
ORDER BY scheduled_at ASC;
EOF
)

if [[ -n "$PENDING" ]]; then
    while IFS='|' read -r ID MSG TARGET CHAN; do
        echo "[$(date '+%H:%M:%S')] Sending message $ID to $TARGET..."

        # Retry with exponential backoff (3 attempts)
        SENT_OK=0
        for attempt in 1 2 3; do
            if openclaw message send --message "$MSG" --target "$TARGET" --channel "$CHAN" --json >/dev/null 2>&1; then
                SENT_OK=1
                break
            fi
            echo "[$(date '+%H:%M:%S')] Attempt $ID failed (try $attempt/3)..."
            sleep $((2 ** attempt))  # 2s, 4s, 8s
        done

        if [[ "$SENT_OK" -eq 1 ]]; then
            sqlite3 "$DB_FILE" <<EOF
UPDATE telegram_queue
SET status = 'sent', sent_at = '$NOW'
WHERE id = $ID;
EOF
        else
            echo "[$(date '+%H:%M:%S')] Message $ID FAILED after 3 attempts."
            sqlite3 "$DB_FILE" <<EOF
UPDATE telegram_queue
SET status = 'failed', sent_at = '$NOW'
WHERE id = $ID;
EOF
        fi
    done <<< "$PENDING"
fi

# --- Process timeouts ---
TIMEOUTS=$(sqlite3 "$DB_FILE" <<EOF
SELECT id, reminder_type, reminder_date, reminder_id, follow_up_message
FROM reminder_timeouts
WHERE follow_up_sent = 0
  AND datetime(sent_at, '+' || timeout_minutes || ' minutes') <= '$NOW';
EOF
)

if [[ -n "$TIMEOUTS" ]]; then
    while IFS='|' read -r ID RTYPE RDATE RID FMSG; do
        # Check if the user already confirmed
        CONFIRMED=$(sqlite3 "$DB_FILE" <<EOF
SELECT CASE
    WHEN '$RTYPE' = 'water' THEN (SELECT confirmed FROM water_log WHERE date = '$RDATE')
    WHEN '$RTYPE' LIKE 'walk%' THEN (SELECT confirmed FROM walk_log WHERE date = '$RDATE')
    WHEN '$RTYPE' LIKE 'gym%' THEN (SELECT attended FROM gym_log WHERE date = '$RDATE')
    WHEN '$RTYPE' = 'dinner' THEN (SELECT MAX(confirmed) FROM eating_log WHERE date = '$RDATE' AND meal_type = 'dinner_check')
    WHEN '$RTYPE' IN ('wind-down','reading') THEN (SELECT confirmed FROM reading_log WHERE date = '$RDATE')
    ELSE 0
END;
EOF
        )

        if [[ "$CONFIRMED" != "1" ]]; then
            echo "[$(date '+%H:%M:%S')] Timeout follow-up for $RID..."
            for attempt in 1 2 3; do
                if openclaw message send --message "$FMSG" --target "$TARGET" --channel "telegram" --json >/dev/null 2>&1; then
                    break
                fi
                sleep $((2 ** attempt))
            done
        fi

        sqlite3 "$DB_FILE" <<EOF
UPDATE reminder_timeouts
SET follow_up_sent = 1, follow_up_sent_at = '$NOW'
WHERE id = $ID;
EOF
    done <<< "$TIMEOUTS"
fi

echo "Queue processed at $NOW"
