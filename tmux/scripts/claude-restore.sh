#!/usr/bin/env bash
# Run by tmux-resurrect in a restored pane: resume this pane's saved Claude session.
dir="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"
[ -d "$dir" ] || dir="$HOME/.tmux/resurrect"
key=$(tmux display -p -t "$TMUX_PANE" '#{session_name}:#{window_index}.#{pane_index}')
sid=$(awk -F'\t' -v k="$key" '$1==k {print $2; exit}' "$dir/claude-sessions.tsv" 2>/dev/null)
if [ -n "$sid" ]; then exec claude --resume "$sid"; else exec claude --continue; fi
