---
description: Archive the current session transcript
allowed-tools: Bash(${CLAUDE_PLUGIN_ROOT}/scripts/*), Bash(ls:*), Bash(head:*)
---

# Archive Current Session

Archive the most recently modified session in the current project.

First, find the current project's session directory and most recent session:
```bash
PROJECT_DIR=$(echo "$PWD" | sed 's|[^A-Za-z0-9]|-|g')
SESSION_DIR="$HOME/.claude/projects/$PROJECT_DIR"
LATEST=$(ls -t "$SESSION_DIR"/*.jsonl 2>/dev/null | head -1)
```

Then archive it:
```bash
echo "{\"transcript_path\": \"$LATEST\"}" | ${CLAUDE_PLUGIN_ROOT}/scripts/archive.sh
```

Report whether the archive completed successfully.
