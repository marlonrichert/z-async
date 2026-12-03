#!/bin/zsh
#
# Manual regression test for the kill-ring leak fixed by
# .zasync._line-pre-redraw / .zasync._fd-callback (see
# Tests/kill-flag-tracking.test.zsh for why this can't be automated: it
# needs a live terminal + ZLE, which zpty can't reliably drive).
#
# Usage: in an interactive zsh, from the repo root:
#   source ./Tests/Manual/kill-sequence.zsh

typeset -g REPO=${0:A:h:h:h}

fpath=( $REPO $fpath )
autoload -Uz zasync
zasync help >/dev/null

manual-kill-sequence-worker() { }
zle -N manual-kill-sequence-worker

manual-kill-sequence-cb() { }
zle -N manual-kill-sequence-cb

manual-kill-sequence-hook() {
  zasync start manual-kill-sequence-slot \
      manual-kill-sequence-worker manual-kill-sequence-cb
}
zle -N manual-kill-sequence-hook

autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-pre-redraw manual-kill-sequence-hook

bindkey '^W' backward-kill-word

cat <<'EOF'

Manual kill-sequence test set up. A no-op async worker now starts on every
line-pre-redraw, so any callback is in flight while you type.

Steps:
  1. Type: 12
  2. Press ^W (backward-kill-word)
  3. Type: 34
  4. Press ^W (backward-kill-word)
  5. Type: ab
  6. Press Left.
  7. Wait about half a second for the callback to fire.
  8. Press ^Y (yank).
  9. Wait about half a second.
 10. Press Alt-y (yank-pop).

Expected: after step 8, the line reads "a34b". After step 10, it reads
"a12b", with the cursor before "b".

Before the fix: the line reads "a3412b", with nothing to yank-pop to.

EOF
