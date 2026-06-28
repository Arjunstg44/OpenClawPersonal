#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="$SCRIPT_DIR/../state"
DB_FILE="$STATE_DIR/discipline.sqlite"

mkdir -p "$STATE_DIR"

sqlite3 "$DB_FILE" <<'EOF'
-- Discipline tracking database for OpenClaw Personal Assistant

PRAGMA journal_mode=WAL;
PRAGMA foreign_keys=ON;

CREATE TABLE IF NOT EXISTS water_log (
    date TEXT PRIMARY KEY,
    time_reminded TEXT,
    time_confirmed TEXT,
    confirmed INTEGER NOT NULL DEFAULT 0,
    type TEXT
);

CREATE TABLE IF NOT EXISTS walk_log (
    date TEXT PRIMARY KEY,
    time_reminded TEXT,
    duration_min INTEGER,
    calories INTEGER,
    confirmed INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS gym_log (
    date TEXT PRIMARY KEY,
    time_reminded TEXT,
    time_started TEXT,
    time_finished TEXT,
    attended INTEGER NOT NULL DEFAULT 0,
    workout_type TEXT,
    notes TEXT
);

CREATE TABLE IF NOT EXISTS cooking_log (
    date TEXT PRIMARY KEY,
    meal_prep_done INTEGER NOT NULL DEFAULT 0,
    proteins TEXT,
    carbs TEXT,
    vegetables TEXT,
    leftovers_count INTEGER
);

CREATE TABLE IF NOT EXISTS eating_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date TEXT NOT NULL,
    meal_time TEXT NOT NULL,
    meal_type TEXT NOT NULL,
    description TEXT,
    confirmed INTEGER NOT NULL DEFAULT 0,
    calories_est INTEGER,
    protein_g REAL,
    carbs_g REAL,
    fat_g REAL,
    notes TEXT
);

CREATE TABLE IF NOT EXISTS reading_log (
    date TEXT PRIMARY KEY,
    time_reminded TEXT,
    confirmed INTEGER NOT NULL DEFAULT 0,
    book TEXT,
    notes TEXT
);

CREATE TABLE IF NOT EXISTS telegram_queue (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    message TEXT NOT NULL,
    target TEXT NOT NULL,
    channel TEXT NOT NULL DEFAULT 'telegram',
    scheduled_at TEXT NOT NULL,
    sent_at TEXT,
    status TEXT NOT NULL DEFAULT 'pending',
    reminder_id TEXT,
    follow_up_message TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS reminder_timeouts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    reminder_type TEXT NOT NULL,
    reminder_date TEXT NOT NULL,
    reminder_id TEXT NOT NULL,
    sent_at TEXT NOT NULL,
    timeout_minutes INTEGER NOT NULL DEFAULT 30,
    follow_up_message TEXT NOT NULL,
    follow_up_sent INTEGER NOT NULL DEFAULT 0,
    follow_up_sent_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_queue_status ON telegram_queue(status, scheduled_at);
CREATE INDEX IF NOT EXISTS idx_queue_reminder ON telegram_queue(reminder_id);
CREATE INDEX IF NOT EXISTS idx_timeout_pending ON reminder_timeouts(follow_up_sent, reminder_date);
CREATE INDEX IF NOT EXISTS idx_eating_date ON eating_log(date);
EOF

echo "Database initialized at $DB_FILE"
