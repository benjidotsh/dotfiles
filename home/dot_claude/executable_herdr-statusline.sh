#!/bin/bash
# Saves this Claude session's context use for Herdr's agents ring. Prints nothing, so the status line stays empty.
[ -n "${HC_TERMINAL_ID-}" ] && command -v jq >/dev/null 2>&1 || { cat >/dev/null; exit 0; }
dir="$HOME/.cache/herdr-context"
[ -d "$dir" ] || mkdir -p "$dir"
out="$dir/$HC_TERMINAL_ID.json"
jq -c '
  (.context_window // {}) as $c
  | ($c.current_usage // {}) as $u
  | (($u.input_tokens // 0) + ($u.cache_creation_input_tokens // 0) + ($u.cache_read_input_tokens // 0)) as $used
  | {pct: ($c.used_percentage // ($used * 100 / ($c.context_window_size // 200000))), used: $used}' \
  > "$out.tmp" 2>/dev/null && mv "$out.tmp" "$out" || rm -f "$out.tmp"
