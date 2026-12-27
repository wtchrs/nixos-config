#!/bin/bash
# Before running this script,
# make sure you have "gtk-single-instance=false" set in your Ghostty config

set -euo pipefail

# The reply is an error object when no window has focus.
focused_node=$(umbriel focused-window --json 2>/dev/null || true)

# Fallback if the reply is not JSON
if ! jq -e . >/dev/null 2>&1 <<<"$focused_node"; then
  ghostty &
  exit 0
fi

focused_pid=$(jq -r '(.ok // .) | .pid // empty' <<<"$focused_node")
app_id=$(jq -r '(.ok // .) | .app_id // empty' <<<"$focused_node")

# Fallback if no focused window or not Ghostty
if [[ -z "$focused_pid" ]] || [[ "$focused_pid" -le 0 ]] || [[ "${app_id,,}" != *"ghostty"* ]]; then
  ghostty &
  exit 0
fi

# pgrep exits 1 when Ghostty has no child process; fall back to the Ghostty PID.
child_pid=$(pgrep -P "$focused_pid" --oldest || true)
target_pid="${child_pid:-$focused_pid}"

if cwd=$(readlink "/proc/${target_pid}/cwd") && [[ -d "$cwd" ]]; then
  ghostty --working-directory="$cwd" &
else
  # Fallback if directory resolution fails
  ghostty &
fi
