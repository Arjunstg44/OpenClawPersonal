#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$SCRIPT_DIR/../state/discipline.sqlite"

usage() {
    echo "Usage: $0 <water|walk|walk-followup|gym-remind|gym-followup|dinner|wind-down|reading>"
    exit 1
}

TYPE="$1"
[[ -z "$TYPE" ]] && usage

DATE=$(date '+%Y-%m-%d')
TIME=$(date '+%H:%M:%S')
DOW=$(date '+%u')  # 1=Mon ... 7=Sun

# Load env vars if .env exists at project root
ENV_FILE="$SCRIPT_DIR/../../.env"
if [[ -f "$ENV_FILE" ]]; then
    # Strip CR so a Windows/CRLF-edited .env still works
    set -a
    source <(sed 's/\r$//' "$ENV_FILE")
    set +a
fi

TARGET="${TELEGRAM_TARGET_ID:-6674189228}"

# Ensure DB and today's row exist
if [[ ! -f "$DB_FILE" ]]; then
    "$SCRIPT_DIR/init-discipline-db.sh"
fi

sqlite3 "$DB_FILE" "INSERT OR IGNORE INTO water_log(date) VALUES('$DATE');"
sqlite3 "$DB_FILE" "INSERT OR IGNORE INTO walk_log(date) VALUES('$DATE');"
sqlite3 "$DB_FILE" "INSERT OR IGNORE INTO gym_log(date) VALUES('$DATE');"
sqlite3 "$DB_FILE" "INSERT OR IGNORE INTO reading_log(date) VALUES('$DATE');"

case "$TYPE" in
    water)
        MSG="Good morning Arjun! Time for your warm water with apple cider vinegar. Drink up and confirm when done."
        FUP="It's been 30 minutes. Did you drink your warm water? Reply with what you had (warm ACV / warm / cold / skipped)."
        sqlite3 "$DB_FILE" "UPDATE water_log SET time_reminded = '$TIME' WHERE date = '$DATE';"
        ;;
    walk)
        MSG="Morning walk time! 7:30 AM — get moving. Reply with duration and calories when you're back."
        FUP="Checking in on your morning walk. Did you go? If yes, how long and how many calories?"
        sqlite3 "$DB_FILE" "UPDATE walk_log SET time_reminded = '$TIME' WHERE date = '$DATE';"
        ;;
    walk-followup)
        MSG="Noon check: Did you complete your morning walk? Share your stats if you haven't already."
        FUP=""
        ;;
    gym-remind)
        if [[ $DOW -ge 6 ]]; then
            echo "Weekend — gym reminder skipped."; exit 0
        fi
        MSG="Gym time approaching! Get ready — you should be leaving by 7:00 PM for your workout."
        FUP="Did you head to the gym? Let me know if you're going or skipping today."
        sqlite3 "$DB_FILE" "UPDATE gym_log SET time_reminded = '$TIME' WHERE date = '$DATE';"
        ;;
    gym-followup)
        if [[ $DOW -ge 6 ]]; then
            echo "Weekend — gym follow-up skipped."; exit 0
        fi
        MSG="8:00 PM check: Is your workout wrapped up? How did it go?"
        FUP="Still at the gym or did you skip? Give me an update."
        ;;
    dinner)
        MSG="Dinner check — did you eat? What did you have? Log your macros if you can."
        FUP="It's 9:30 PM. Still haven't logged dinner. Did you eat or skip?"
        sqlite3 "$DB_FILE" "INSERT OR IGNORE INTO eating_log(date,meal_time,meal_type,description) VALUES('$DATE','$TIME','dinner_check','pending');"
        ;;
    wind-down)
        MSG="[SCHOLAR MODE] Wind-down time. Put the screens away. Pick up your book — tell me what you're reading tonight and we'll discuss it."
        FUP="10:00 PM check. Are you reading? If so, what book and what themes are jumping out at you?"
        sqlite3 "$DB_FILE" "UPDATE reading_log SET time_reminded = '$TIME' WHERE date = '$DATE';"
        ;;
    reading)
        MSG="Reading wrap-up time. What did you read tonight? Summarize briefly, then go to sleep."
        FUP="11:30 PM. Still awake? Wrap up and sleep."
        ;;
    *)
        echo "Unknown reminder type: $TYPE"
        exit 1
        ;;
esac

# Queue the main message via the queue script
"$SCRIPT_DIR/telegram-queue.sh" --message "$MSG" --target "$TARGET" --channel "telegram"

# Queue timeout follow-up if defined
if [[ -n "$FUP" ]]; then
    "$SCRIPT_DIR/telegram-timeout.sh" --reminder-id "$TYPE-$DATE" --reminder-type "$TYPE" --timeout 30 --follow-up "$FUP"
fi

echo "Reminder '$TYPE' queued for $DATE."
