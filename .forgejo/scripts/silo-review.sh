#!/usr/bin/env bash
# Run the silo reviewer, which writes review.md and verdict.txt.
#
# Required env:
#   MODEL, MAX_TURNS, CLAUDE_CODE_OAUTH_TOKEN, GH_TOKEN

set -euo pipefail

: "${MODEL:?MODEL required}"
: "${MAX_TURNS:?MAX_TURNS required}"

sed -e "s#\${MAX_TURNS}#${MAX_TURNS}#g" .forgejo/prompts/silo-review.md > prompt.md

git_silo="git --git-dir=silo-upstream.git"

claude -p \
  --model "$MODEL" \
  --max-turns "$MAX_TURNS" \
  --output-format json \
  --setting-sources user \
  --allowedTools "Read,Glob,Grep,Write,Bash(${git_silo} show:*),Bash(${git_silo} log:*),Bash(${git_silo} diff:*),Bash(${git_silo} grep:*),Bash(gh issue view:*),Bash(gh api:*)" \
  --disallowedTools "Task,Agent" \
  < prompt.md > claude-exec.json || {
  rc=$?
  jq '{subtype, is_error, num_turns, result}' claude-exec.json || tail -c 4000 claude-exec.json
  exit "$rc"
}
