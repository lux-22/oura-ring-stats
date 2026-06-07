#!/bin/bash
# Sync Oura sleep/readiness to central oura_scores.md and individual daily notes
# Uses printf append — safe because all existing files were backfilled;
# the cron only writes to brand-new files (just the ## header line).

OURA_DIR="/root/repo/oura-ring-stats"
PYTHON_BIN="$OURA_DIR/.venv/bin/python"
OBSIDIAN_DIR="/root/thinking_vault/Calendar"
CENTRAL_FILE="/root/thinking_vault/Oura Scores.md"

# 1. Initialize central file if it doesn't exist
if [ ! -f "$CENTRAL_FILE" ]; then
    echo "## 📊 Oura Historical Scores" > "$CENTRAL_FILE"
    echo "| Date | Readiness | Sleep |" >> "$CENTRAL_FILE"
    echo "| :--- | :--- | :--- |" >> "$CENTRAL_FILE"
fi

# 2. Fetch data (last 7 days to catch any missed days)
cd "$OURA_DIR"
$PYTHON_BIN fetch_readiness_sleep_last_7_days.py | tail -n +2 | sort | while read -r date readiness sleep; do

    # --- Part A: Update Daily Note ---
    DAILY_FILE="$OBSIDIAN_DIR/$date.md"
    if [ ! -f "$DAILY_FILE" ]; then
        echo "## 📅 $date" > "$DAILY_FILE"
    fi
    if ! grep -q "Oura Stats" "$DAILY_FILE"; then
        printf '\n### Oura Stats\n**Readiness:** %s · **Sleep:** %s\n' "$readiness" "$sleep" >> "$DAILY_FILE"
    fi

    # --- Part B: Append to Central Table (if not already there) ---
    if ! grep -q "$date" "$CENTRAL_FILE"; then
        echo "| $date | $readiness | $sleep |" >> "$CENTRAL_FILE"
    fi
done
