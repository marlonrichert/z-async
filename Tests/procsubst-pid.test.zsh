#!/usr/bin/env zsh
# `.zasync.cancel` kills the worker by the pid that `.zasync.start` reads from
# `$sysparams[procsubstpid]`. `.zasync.start` needs ZLE, so check here that
# `zasync`'s module loading makes that pid available.
local -i fd=0
sysopen -r -o cloexec -u fd <( : )
local pid=
(( ${+sysparams} )) &&
  pid=${sysparams[procsubstpid]-}
exec {fd}<&-

assert 'sysopen on a process substitution yields its pid' $(( pid > 0 )) 1
