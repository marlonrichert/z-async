#!/bin/zsh
typeset out= rc=
out=$( zasync version )
rc=$?

assert 'zasync version exits 0' $rc 0
assert 'zasync version prints a semver version' \
  "${${(M)out:#<->.<->.<->}:+semver}" semver

autoload -Uz is-at-least
is-at-least 1.0.0 ${out:-0}
assert 'zasync version is at least 1.0.0' $? 0

typeset help=
help=$( zasync help )
[[ $help == *$'\n  version '* ]]
assert 'zasync help lists version' $? 0
