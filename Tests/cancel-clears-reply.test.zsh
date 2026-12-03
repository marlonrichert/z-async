#!/bin/zsh
_zasync_fd[s]=15
_zasync_reply[s]=old-result

.zasync.cancel s 2>/dev/null

assert 'reply is empty after cancel' "${_zasync_reply[s]-}" ''

# After delivery, `.zasync._fd-callback` has already unset `_zasync_fd[s]`
# but kept the reply.
reset_state
_zasync_reply[s]=delivered-result

.zasync.cancel s

assert 'delivered reply is empty after cancel' "${_zasync_reply[s]-}" ''
