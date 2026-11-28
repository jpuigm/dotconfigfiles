#!/usr/bin/env bash
# Resurrect post-save hook: record which Claude session ID runs in each tmux pane,
# keyed by session:window.pane, so claude-restore.sh can resume the exact conversation.
out="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect/claude-sessions.tsv"
[ -d "$(dirname "$out")" ] || out="$HOME/.tmux/resurrect/claude-sessions.tsv"
tmp="$out.tmp"
: > "$tmp"
for f in "$HOME"/.claude/sessions/*.json; do
  [ -e "$f" ] || continue
  read -r pid sid pane < <(jq -r '[.pid, .sessionId, (.tmux // "")] | @tsv' "$f" 2>/dev/null)
  [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null || continue
  pane_id="${pane##*.}"                      # "0:@8.%17" -> "%17"
  [ -n "$pane_id" ] || continue
  key=$(tmux display -p -t "$pane_id" '#{session_name}:#{window_index}.#{pane_index}' 2>/dev/null) || continue
  printf '%s\t%s\n' "$key" "$sid" >> "$tmp"
done
mv "$tmp" "$out"
