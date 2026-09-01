# timestamp-tracker

Automatically tracks timestamps of user prompts and Claude responses to provide temporal context within sessions.

This plugin works entirely through hooks — no manual commands or configuration needed. It captures timing data as you interact with Claude Code, making timestamps available for downstream tools and analysis.

Each prompt gets a line like:

    [Timestamps] 12:05pm Tue 2026-09-01 PDT | 4 min since Claude's last reply | 27 min since session start

Intervals rather than two clock readings, because Claude has no felt sense of elapsed
time and fills the gap with human-scale guesses (2026-09-01: "forty minutes" for a
four-minute read, with both timestamps in context).
