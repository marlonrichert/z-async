#!/bin/zsh
# `.zasync._line-pre-redraw` itself needs no ZLE state beyond `$CUTBUFFER` and
# `$killring`, so its kill-vs-no-kill classification is testable headlessly.
# What is not testable here is `.zasync._fd-callback` re-applying `$_zasync_kill`
# via `zle -f kill` (see Tests/buffering.test.zsh's manual regression test).

typeset CUTBUFFER=
typeset -a killring=()
_zasync_kill_state_set=0

.zasync._line-pre-redraw
assert 'no kill flag before the first tracked command' "$_zasync_kill" 0

.zasync._line-pre-redraw
assert 'typing (no kill/yank, no CUTBUFFER/killring change) is not a kill' \
  "$_zasync_kill" 0

killring=( 12 )
CUTBUFFER=34
.zasync._line-pre-redraw
assert 'a kill that pushes onto the kill ring is a kill' "$_zasync_kill" 1

CUTBUFFER=34
.zasync._line-pre-redraw
assert 'an unchanged buffer/kill-ring after a kill is not a kill' "$_zasync_kill" 0

# Manual regression test (needs a live terminal + ZLE): in an interactive
# zsh, from the repo root, `source ./Tests/Manual/kill-sequence.zsh`. See
# also the kill tracking notes in .claude/CLAUDE.md.
