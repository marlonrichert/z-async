# zasync

A minimal, correct async framework for [Zsh Line Editor
(ZLE)](https://zsh.sourceforge.io/Doc/Release/Zsh-Line-Editor.html).

`zasync` is an autoloadable function that lets you run a shell command in the
background and get notified via a ZLE widget when the output is ready — no
subshells, no polling, no stale results.

## Features

- **Slot-based cancellation** — starting a new job for a slot automatically
  cancels any previous in-flight job for that slot.
- **Stale-result protection** — results are discarded if the directory changed
  between launch and delivery.
- **Sequence-number ordering** — only the most recently started job per slot can
  deliver results; earlier jobs that finish late are silently dropped.
- **Yank/kill-safe** — the ZLE flag passed at delivery time is compatible with
  active yank and kill widget sequences.


## Requirements

- Zsh 5.8 or later (needs `$sysparams[procsubstpid]`, plus `sysopen` and `zle -Fw`)


## Installation

Besides cloning the repo, `zasync` does not require any actual installation.
Just make sure its autoloaded at least once before using it:

```zsh
autoload -Uz /absolute/path/to/zasync  # No need to add to $fpath this way.
```

### Packaging

- Install the `zasync` file and the `Functions/` dir side by side, because
  `zasync` loads its subfunctions from `Functions/` next to itself.
- Symlink `zasync` into Zsh's `site-functions` dir, so it's on the default
  `$fpath`. `zasync` resolves the symlink to find `Functions/`.
- Install only one copy per system, because all plugins in a shell share the
  one loaded `zasync`.


## Usage

Always load `zasync` via `autoload`, not by `source`-ing the file directly —
`zasync` refuses to run and warns if sourced. Autoloading keys a function by
name, so at most one `zasync` implementation can ever be loaded at a time.

### Commands

| Command | Description |
|---|---|
| `start <slot> <worker> <cb>` | Run `<worker>` asynchronously; call ZLE widget `<cb>` when done. Worker stderr is discarded; wrap your worker function if you need it elsewhere. |
| `cancel <slot>` | Cancel any in-flight job for `<slot>`. |
| `reply <slot>` | Print the most recent output received for `<slot>`. Empty before the first delivery or after `cancel`. |
| `version` | Print `zasync`'s version. See [Versioning](#versioning). |
| `help [command]` | Show help for all commands or a single `<command>`. |


### Parameters

| Parameter | Description |
|---|---|
| `slot` | A name that uniquely identifies this background job. Starting a new job with the same slot cancels the previous one. |
| `worker` | The name of a command or function to run asynchronously (no arguments). Its stdout is captured and stored. |
| `cb` | The name of a ZLE widget to invoke when the worker finishes. Inside the widget, call `zasync reply <slot>` to retrieve the output. |


### Example

```zsh
# Define a worker function
_my_worker() {
  git rev-parse --abbrev-ref HEAD
}

# Define a ZLE widget to receive the result
_my_callback() {
  local branch
  branch=$(zasync reply git-branch)
  # update your prompt, etc.
  zle reset-prompt
}
zle -N _my_callback

autoload -Uz zasync  # This assumes zasync's dir is in your $fpath.
zasync start git-branch _my_worker _my_callback

# Re-trigger on every prompt
precmd() {
  zasync start git-branch _my_worker _my_callback
}
```

Since `start` cancels any previous job for the slot, and `cancel` clears its
reply, a widget that renders `zasync reply` on every prompt will empty each
cycle until the new result lands, rather than holding the previous value.


### Global variables

`zasync` stores state in associative arrays prefixed with `_zasync_`. These are
internal and subject to change; do not rely on them directly — use `zasync
reply` instead.


## Versioning

`zasync` follows [semantic versioning](https://semver.org): a change that
breaks callers, such as to a command, its arguments, or how `zasync` calls the
callback widget, bumps the major version.

To check whether the loaded `zasync` is compatible, check that its version is in
range:

```zsh
autoload -Uz is-at-least
# Versions before 1.0.0 have no `version` command. Use 0 for them, because
# is-at-least treats an empty version as $ZSH_VERSION.
local v=${$(zasync version 2>/dev/null):-0}
local vge=1.0.0  # v >= vge: has the features you use.
local vlt=2.0.0  # v < vlt: has no breaking changes.
is-at-least $vge $v && ! is-at-least $vlt $v
```


## Author & License

See the [LICENSE](LICENSE) file for details.
