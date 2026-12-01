#!/usr/bin/env bash
# Run by tmux-resurrect in a restored pane: reopen emacsclient on the path this
# pane had before, showing magit-status when that path is inside a git repo.
dir="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"
[ -d "$dir" ] || dir="$HOME/.tmux/resurrect"

# This pane's saved command line: last field of its "pane" line, minus the leading ":"
read -r s w p < <(tmux display -p -t "$TMUX_PANE" '#{session_name} #{window_index} #{pane_index}')
cmd=$(awk -F'\t' -v s="$s" -v w="$w" -v p="$p" \
  '$1=="pane" && $2==s && $3==w && $6==p {print substr($NF,2); exit}' "$dir/last" 2>/dev/null)
target="${cmd#*emacsclient}"; target="${target#*-t}"; target="${target# }"
target="${target:-.}"
target="${target/#\~/$HOME}"

# The daemon may still be starting right after login; wait for it briefly
for _ in $(seq 20); do emacsclient -e t >/dev/null 2>&1 && break; sleep 0.5; done

[ -d "$target" ] && repo_dir="$target" || repo_dir="$(dirname "$target")"
if root=$(git -C "$repo_dir" rev-parse --show-toplevel 2>/dev/null); then
  exec emacsclient -t -e "(progn (magit-status \"$root\") (delete-other-windows))"
else
  exec emacsclient -t "$target"
fi
