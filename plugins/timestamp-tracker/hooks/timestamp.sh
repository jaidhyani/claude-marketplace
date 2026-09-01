#!/bin/bash
# Timestamp tracking for Claude.
# Stop hook records when Claude finished; UserPromptSubmit emits a line like
#   [Timestamps] 12:05pm Tue 2026-09-01 PDT | 4 min since Claude's last reply | 27 min since session start
# Session start = the first submit this hook sees for the session_id.
# Rationale: Claude has no interoception for elapsed time and confabulates human-scale
# durations ("forty minutes" for a four-minute read); handing it the intervals beats
# handing it two clock readings it has to subtract and won't.

EVENT_TYPE="${1:-event}"

INPUT=$(cat)
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // "default"')

STOP_FILE="/tmp/claude-timestamp-${SESSION_ID}.txt"      # epoch of Claude's last stop
START_FILE="/tmp/claude-timestamp-${SESSION_ID}.start"   # epoch of first submit

NOW=$(date '+%s')

fmt_dur() {  # seconds -> "<1 min" | "7 min" | "1h 12m" | "2d 3h"
    local s=$1
    if   [ "$s" -lt 60 ];    then echo "<1 min"
    elif [ "$s" -lt 3600 ];  then echo "$((s/60)) min"
    elif [ "$s" -lt 86400 ]; then echo "$((s/3600))h $(( (s%3600)/60 ))m"
    else                          echo "$((s/86400))d $(( (s%86400)/3600 ))h"
    fi
}

if [ "$EVENT_TYPE" = "stop" ]; then
    echo "$NOW" > "$STOP_FILE"
    exit 0
fi

if [ "$EVENT_TYPE" = "submit" ]; then
    [ -f "$START_FILE" ] || echo "$NOW" > "$START_FILE"
    START=$(cat "$START_FILE")

    # 12-hour clock, no leading zero on the hour
    CLOCK=$(date -r "$NOW" '+%-I:%M%p %a %Y-%m-%d %Z' | sed 's/AM/am/; s/PM/pm/')

    if [ -f "$STOP_FILE" ]; then
        LAST=$(cat "$STOP_FILE")
        case "$LAST" in
            *[!0-9]*) SINCE_REPLY="last reply time unparseable (pre-epoch format)" ;;
            *)        SINCE_REPLY="$(fmt_dur $((NOW - LAST))) since Claude's last reply" ;;
        esac
    else
        SINCE_REPLY="first message of the session"
    fi
    SINCE_START="$(fmt_dur $((NOW - START))) since session start"

    CONTEXT="[Timestamps] $CLOCK | $SINCE_REPLY | $SINCE_START"

    jq -n --arg c "$CONTEXT" '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:$c}}'
    exit 0
fi
