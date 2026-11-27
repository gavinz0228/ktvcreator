#!/bin/sh
# Periodically upgrade yt-dlp inside the ktvcreator container.
# Invoked by /etc/cron.d/ktvcreator.
set -u

LOG=/var/log/ytdlp-update.log
PY=python3.10
MAX_BYTES=1048576

# Keep the log from growing forever: rotate once it exceeds MAX_BYTES.
if [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt "$MAX_BYTES" ]; then
    mv -f "$LOG" "$LOG.1"
fi

echo "[$(date -Is)] starting yt-dlp update" >> "$LOG"

if "$PY" -m pip install --upgrade --no-cache-dir yt-dlp >> "$LOG" 2>&1; then
    echo "[$(date -Is)] yt-dlp is now $("$PY" -m yt_dlp --version 2>/dev/null || echo unknown)" >> "$LOG"
else
    echo "[$(date -Is)] yt-dlp update FAILED (see output above)" >> "$LOG"
fi
