# Heartbeat — Personal Discipline & Automation

Timezone: America/Chicago (Central).

## Agent Instructions

On every heartbeat poll:

1. **Load state DB** at `workspace/state/discipline.sqlite`
2. **Check current time** and run time-gated discipline checks below
3. **Run `workspace/scripts/telegram-process-queue.sh`** to flush pending messages and timeout follow-ups
4. **Compile yesterday's data** into `memory/YYYY-MM-DD.md` if not yet done
5. **Update MEMORY.md** with streaks and trends if this is the daily deep sweep (around 09:00 AM)

## Time-Gated Discipline Checks

| Time Range | Action |
|------------|--------|
| 07:00-07:15 | If water reminder not sent today: run `send-discipline-reminder.sh water` |
| 07:30-07:45 | If walk reminder not sent today: run `send-discipline-reminder.sh walk` |
| 12:00-12:15 | If walk not confirmed: run `send-discipline-reminder.sh walk-followup` |
| 18:30-18:45 | If gym reminder not sent today (Mon-Fri only): run `send-discipline-reminder.sh gym-remind` |
| 20:00-20:15 | If gym not confirmed (Mon-Fri only): run `send-discipline-reminder.sh gym-followup` |
| 21:00-21:15 | Dinner check: run `send-discipline-reminder.sh dinner` |
| 21:30-21:45 | Wind-down reading: run `send-discipline-reminder.sh wind-down` |
| 23:00-23:15 | Reading wrap-up: run `send-discipline-reminder.sh reading` |

Query the SQLite DB to determine whether reminders were already sent:
- `water`: `SELECT time_reminded FROM water_log WHERE date = date('now')`
- `walk`: `SELECT time_reminded FROM walk_log WHERE date = date('now')`
- `gym`: `SELECT time_reminded FROM gym_log WHERE date = date('now')`

Query for confirmations:
- `water`: `SELECT confirmed FROM water_log WHERE date = date('now')`
- `walk` / `walk-followup`: `SELECT confirmed FROM walk_log WHERE date = date('now')`
- `gym` / `gym-followup`: `SELECT attended FROM gym_log WHERE date = date('now')`
- `dinner`: `SELECT MAX(confirmed) FROM eating_log WHERE date = date('now') AND meal_type = 'dinner_check'`
- `wind-down` / `reading`: `SELECT confirmed FROM reading_log WHERE date = date('now')`

**Recording a confirmation** (do this when the user replies that they did the thing — text or voice):
- water: `UPDATE water_log SET confirmed = 1, time_confirmed = time('now') WHERE date = date('now')`
- walk: `UPDATE walk_log SET confirmed = 1, duration_min = ?, calories = ? WHERE date = date('now')`
- gym: `UPDATE gym_log SET attended = 1, time_finished = time('now') WHERE date = date('now')`
- dinner: `UPDATE eating_log SET confirmed = 1, description = ? WHERE date = date('now') AND meal_type = 'dinner_check'`
- reading: `UPDATE reading_log SET confirmed = 1, book = ?, notes = ? WHERE date = date('now')`

Setting `confirmed = 1` stops the queued timeout follow-up from firing (the queue processor checks these fields).

## Voice Message Handling

If the user sends a voice message on Telegram:
1. Transcribe it using `openai-whisper-api` or any available transcription tool
2. Treat the transcribed text as a normal reply for confirmation, logging, and escalation
3. Do NOT ask the user to type instead — voice is a valid input channel
4. Log the intent in the appropriate SQLite table (water_log, walk_log, gym_log, eating_log, reading_log) and set its `confirmed`/`attended` flag (see "Recording a confirmation" above)

## Scholar Mode

- When wind-down reminder fires at 21:30, the message includes `[SCHOLAR MODE]`.
- The agent should load `profiles/scholar.md` and engage in critical analytical book discussion.
- Log reading notes to the daily memory file under a "Reading" section.
- Reading wrap-up at 23:00 should reference the evening's discussion and transition to sleep.

## Proactive Work (Any Time)

- Read and organize memory files
- Review unconfirmed discipline items and queue follow-ups via scripts
- Update streak counters in MEMORY.md using DB queries
- Check scroll.md for unchecked items and nudge user if items sit for >7 days
- Process eating_log entries and compile summaries
- Transcribe and handle any queued voice messages

## When to Stay Quiet

- Late night (23:15-06:00) unless urgent — but 23:00 reading wrap-up is scheduled, so allow that window
- All discipline items confirmed for today
- Nothing new since last check (<30 min)
- 3+ consecutive unread messages exist (spam guard — pause non-urgent reminders for 6h)

If no action needed, reply: HEARTBEAT_OK

