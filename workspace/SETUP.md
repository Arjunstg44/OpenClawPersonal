# OpenClaw Personal — One-Time Setup Guide

> **Platform: Windows + WSL.** OpenClaw and these bash scripts run **inside WSL (Ubuntu)**, not native Windows.
> Install this folder in the **WSL home filesystem** at `~/OpenClawPersonal` (do **not** run it from `/mnt/c/...` —
> execute bits and SQLite WAL locking are unreliable on the Windows drive). All paths below assume `~/OpenClawPersonal`.

## Step 0a: Windows / WSL Prerequisites (do this first)

```bash
# Inside your WSL (Ubuntu) shell:
sudo apt update && sudo apt install -y sqlite3 coreutils sed   # bash/date/sed/sqlite3

# Confirm the OpenClaw CLI is on the WSL PATH (it must run in the SAME WSL env as these scripts):
which openclaw && openclaw --version
# If 'openclaw' is not found here, install/expose it inside WSL — a Windows-only install is not reachable from these scripts.

# Place the folder in the WSL home filesystem (NOT /mnt/c):
#   mv /mnt/c/Users/<you>/Downloads/OpenClawPersonal ~/OpenClawPersonal   # or git clone into ~
cd ~/OpenClawPersonal
```

> **⚠ Security — rotate your keys.** `openclaw.json` previously contained live secrets and was tracked in git
> (and is in git history). Before deploying, **rotate** your OpenAI key, Telegram bot token, and gateway token,
> put the new values only in `.env`, and never commit `openclaw.json` (it is now untracked + gitignored). If this
> repo was ever pushed, scrub history with `git filter-repo` / BFG.
>
> **`.env` line endings:** the loaders now strip `\r`, so a Windows-edited `.env` is tolerated — but for safety save
> `.env` with **LF** endings (in VS Code: bottom-right status bar → "CRLF" → switch to "LF").

## What Was Just Created

| File / Dir | Purpose |
|------------|---------|
| `workspace/scroll.md` | Expansion backlog: gym split, cooking rotation, eating log |
| `workspace/eating.md` | Human-readable eating log template |
| `workspace/HEARTBEAT.md` | Agent instructions for discipline checks (replaces empty template) |
| `workspace/scripts/init-discipline-db.sh` | SQLite DB initializer |
| `workspace/scripts/telegram-queue.sh` | Queue a Telegram message for later delivery |
| `workspace/scripts/telegram-timeout.sh` | Schedule a follow-up if user doesn't confirm |
| `workspace/scripts/telegram-process-queue.sh` | Flush queued messages + process timeouts (run by cron) |
| `workspace/scripts/send-discipline-reminder.sh` | Main discipline reminder dispatcher |
| `workspace/state/discipline.sqlite` | Canonical source of truth (water, walk, gym, cooking, eating, queue, timeouts) |

## Step 0: Configure Environment Secrets

Sensitive values are no longer hardcoded. They live in `.env` and are injected at render time.

1. Copy the example file:
```bash
cp .env.example .env
```

2. Fill in your real values in `.env`:
- `GATEWAY_AUTH_TOKEN`
- `OPENAI_API_KEY`
- `TELEGRAM_BOT_TOKEN`
- `TELEGRAM_OWNER_ID` (your Telegram user ID)
- `TELEGRAM_TARGET_ID` (same as owner ID for DMs)
- `LM_API_TOKEN` (if you use LM Studio)
- `LM_STUDIO_BASE_URL` (default: `http://10.0.0.234:8000/v1`)

3. Generate `openclaw.json` from `.env`:
```bash
chmod +x scripts/render-config.sh
./scripts/render-config.sh
```

`openclaw.json` is now gitignored. Never edit it directly — always edit `.env` and re-run `render-config.sh`.

## Step 1: Initialize the Database (Done)

Run once. Creates `workspace/state/discipline.sqlite` with 7 tables:

```bash
cd ~/OpenClawPersonal/workspace/scripts
chmod +x *.sh
./init-discipline-db.sh
```

Tables: `water_log`, `walk_log`, `gym_log`, `cooking_log`, `eating_log`, `reading_log`, `telegram_queue`, `reminder_timeouts`

> **Migrating an existing DB** (init uses `CREATE TABLE IF NOT EXISTS`, so it won't alter an older DB):
> ```bash
> sqlite3 ~/OpenClawPersonal/workspace/state/discipline.sqlite \
>   "ALTER TABLE eating_log ADD COLUMN confirmed INTEGER NOT NULL DEFAULT 0;" 2>/dev/null
> sqlite3 ~/OpenClawPersonal/workspace/state/discipline.sqlite \
>   "CREATE TABLE IF NOT EXISTS reading_log (date TEXT PRIMARY KEY, time_reminded TEXT, confirmed INTEGER NOT NULL DEFAULT 0, book TEXT, notes TEXT);"
> ```
> A fresh `init-discipline-db.sh` already includes both.

## Step 2: Add OpenClaw Cron Jobs

Run each command below once. These fire at exact times via the OpenClaw gateway.

```bash
# 1. Water reminder — 7:00 AM daily
openclaw cron add \
  --name "water-reminder" \
  --description "Morning warm water reminder" \
  --cron "0 7 * * *" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh water'" \
  --tz "America/Chicago"

# 2. Morning walk reminder — 7:30 AM daily
openclaw cron add \
  --name "walk-reminder" \
  --description "Morning walk reminder" \
  --cron "30 7 * * *" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh walk'" \
  --tz "America/Chicago"

# 3. Walk follow-up — 12:00 PM daily
openclaw cron add \
  --name "walk-followup" \
  --description "Walk stats check-in" \
  --cron "0 12 * * *" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh walk-followup'" \
  --tz "America/Chicago"

# 4. Gym reminder — 6:30 PM weekdays only (Mon-Fri)
openclaw cron add \
  --name "gym-remind" \
  --description "Gym prep reminder" \
  --cron "30 18 * * 1-5" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh gym-remind'" \
  --tz "America/Chicago"

# 5. Gym follow-up — 8:00 PM weekdays only (Mon-Fri)
openclaw cron add \
  --name "gym-followup" \
  --description "Gym wrap-up check" \
  --cron "0 20 * * 1-5" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh gym-followup'" \
  --tz "America/Chicago"

# 6. Dinner check — 9:00 PM daily
openclaw cron add \
  --name "dinner-check" \
  --description "Dinner log and macro check" \
  --cron "0 21 * * *" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh dinner'" \
  --tz "America/Chicago"

# 7. Wind-down reading — 9:30 PM daily
openclaw cron add \
  --name "wind-down" \
  --description "Wind-down reading reminder" \
  --cron "30 21 * * *" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh wind-down'" \
  --tz "America/Chicago"

# 8. Reading wrap-up — 11:00 PM daily
openclaw cron add \
  --name "reading-wrapup" \
  --description "Reading wrap-up and sleep push" \
  --cron "0 23 * * *" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./send-discipline-reminder.sh reading'" \
  --tz "America/Chicago"

# 9. Message queue processor — every 2 minutes
openclaw cron add \
  --name "telegram-queue-processor" \
  --description "Flush queued Telegram messages and timeout follow-ups" \
  --cron "*/2 * * * *" \
  --command "sh -lc 'cd ~/OpenClawPersonal/workspace/scripts && ./telegram-process-queue.sh'" \
  --tz "America/Chicago"
```

Verify with:
```bash
openclaw cron list
```

## Step 3: Heartbeat is Live

`workspace/HEARTBEAT.md` now contains time-gated discipline instructions. The agent reads it on every heartbeat poll and:

- Runs the queue processor manually as a backup
- Queries SQLite to avoid double-sending reminders
- Compiles yesterday's data into `memory/YYYY-MM-DD.md`
- Updates `MEMORY.md` with streaks and trends during the 9 AM deep sweep

## How the Telegram Pipeline Works

```
Cron fires at exact time
        |
        v
send-discipline-reminder.sh
        |---> telegram-queue.sh (queue main reminder DM)
        |---> telegram-timeout.sh (queue follow-up in 30 min)

Every 2 minutes:
        |
        v
telegram-process-queue.sh
        |---> Sends any queued messages whose time has come
        |---> Checks if user confirmed; if not, sends follow-up DM
```

## Data Flow

**SQLite (`state/discipline.sqlite`)** = canonical, queryable source of truth  
**Markdown (`memory/YYYY-MM-DD.md`, `eating.md`)** = human-readable daily summaries (agent auto-compiles during heartbeats)

Cross-day queries (streaks, averages) hit SQLite in one SQL statement instead of reading dozens of markdown files.

## Voice Messages

The user may send voice messages on Telegram instead of text. To handle this, enable the transcription skill in `openclaw.json`:

```json
"skills": {
  "entries": {
    "openai-whisper-api": {
      "enabled": true
    }
  }
}
```

Then edit `openclaw.json` and set `"enabled": true` under `skills.entries.openai-whisper-api`. The agent will use this to transcribe voice replies and treat them as normal text input for confirmation, logging, and escalation logic.

## Next Steps

- Fill in `scroll.md` sections (gym split, cooking rotation)
- Add finance tables to SQLite when you define that scope
- Enable `openai-whisper-api` skill for voice message transcription
- Add more skills to `openclaw.json` (e.g., `himalaya` for email, `obsidian` for vault) when needed

## Troubleshooting

**"Database not found"** — Run `init-discipline-db.sh` first.  
**Messages not sending** — Check `openclaw cron list` and `openclaw message send` works manually.  
**Duplicate reminders** — The DB tracks `time_reminded`; `send-discipline-reminder.sh` skips if already set.  
**"Permission denied" running a script** — exec bits were lost (common when the folder is on `/mnt/c`). Run `chmod +x ~/OpenClawPersonal/workspace/scripts/*.sh ~/OpenClawPersonal/scripts/*.sh`, and ideally move the folder to `~/OpenClawPersonal`.  
**"openclaw: command not found" (from cron/scripts)** — the OpenClaw CLI isn't on the WSL PATH. The scripts run inside WSL, so OpenClaw must be installed/reachable there, not only on Windows.  
**Config rejected / `openclaw.json.clobbered.*`** — caused by a CRLF `.env` injecting `\r` into JSON. The loaders now strip `\r`; re-run `./scripts/render-config.sh` after saving `.env` as LF.  
**"database is locked"** — SQLite WAL locking is flaky on the Windows drive; run from `~/OpenClawPersonal`, not `/mnt/c`.  
**Cron paths** — the `--command` lines use `~/OpenClawPersonal/...`; if you installed elsewhere, update each cron job accordingly (`openclaw cron remove` + re-add).
