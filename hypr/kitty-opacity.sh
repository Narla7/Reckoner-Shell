#!/usr/bin/env bash

set -euo pipefail

# Global kitty opacity toggle (mod+SHIFT+T): flips every running kitty
# instance between opaque 1.0 and kitty.conf's 0.5625 default. "launch" opens
# a new kitty using the current mode.
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/narla-shell"
state="$state_dir/kitty-opaque"
transparent=0.5625
opaque=1.0

if [[ ${1:-} == launch ]]; then
    shift
    if [[ -e $state ]]; then
        exec kitty -o background_opacity="$opaque" "$@"
    fi
    exec kitty "$@"
fi

if [[ -e $state ]]; then
    rm -f "$state"
    opacity=$transparent
else
    mkdir -p "$state_dir"
    : > "$state"
    opacity=$opaque
fi

shopt -s nullglob
for sock in "${XDG_RUNTIME_DIR:-/tmp}"/kitty-*; do
    [[ -S $sock ]] || continue
    kitten @ --to "unix:$sock" set-background-opacity --all "$opacity" >/dev/null 2>&1 || true
done
