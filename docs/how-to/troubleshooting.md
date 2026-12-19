---
title: "Troubleshooting"
description: "Fix the most common zsh-vi-mode problems: keybindings of fzf or other plugins overwritten, slow start-up, slow Esc, sourcing .zshrc again, cursor and clipboard issues."
---

# Troubleshooting

For when zsh-vi-mode doesn't work together with your setup. These are the
problems reported most often, each with its cause and fix.

::: tip Check your version first
Run `zvm_version`. Several fixes below came in v0.13.0. Plugin managers
that install from Git (zinit, Antigen, zplug, the Oh My Zsh clone, ...)
update with their own update command; Homebrew, AUR, Nix and other
packages update with the package manager.
:::

## Keys of fzf, another plugin or my `.zshrc` stopped working

For example `ctrl-r` from fzf, the arrow keys of
zsh-history-substring-search, or a `bindkey` in your `.zshrc`.

**Since v0.13.0:** these bindings are kept over the plugin's own, whatever
order things are loaded in. The exception is a key you bind to one of
zle's builtin widgets (such as `history-incremental-search-backward`),
which the plugin binds itself. Bind those after the plugin starts, as
below.

**Before v0.13.0, or for builtin widgets:** load the other plugin, or bind the
key, after zsh-vi-mode has started:

```zsh
# In your .zshrc
function zvm_after_init() {
  [ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
  bindkey '^R' history-incremental-search-backward
}
```

Bindings for normal or visual mode go in `zvm_after_lazy_keybindings`
instead, because those modes are set up the first time you press `Esc`:

```zsh
function zvm_after_lazy_keybindings() {
  bindkey -M vicmd 's' your_normal_widget
}
```

See [Run commands after init](./execute-extra-commands) for all the hooks.

## It stops working after `source ~/.zshrc`

Fixed in v0.13.0: the plugin takes back the vi keymap and its hooks when
your `.zshrc` is sourced again.

On older versions, start a new shell with `exec zsh` instead of sourcing
`.zshrc`.

## The shell starts slowly

The plugin already defers its work to keep start-up fast: it initializes
at the first prompt (`ZVM_INIT_MODE`), and sets up normal and visual mode
keys only the first time you press `Esc` ([lazy keybindings](/reference/configuration#lazy-keybindings)).
So check that your config doesn't turn these off:

- don't set `ZVM_LAZY_KEYBINDINGS=false` unless you need to;
- `ZVM_INIT_MODE=sourcing` initializes right away, which costs a little
  at start-up;
- don't set `ZVM_AUTO_COMPILE=false`: the plugin loads several times
  faster compiled ([compiled loading](/reference/configuration#compiled-loading)).

Since v0.13.0, start-up also no longer searches `$PATH` for the config
function and hooks, which was slow where `$PATH` is long or on slow
disks (for example WSL with Windows paths).

To find what is slow, time a shell with `time zsh -i -c exit`, or profile
it with `zmodload zsh/zprof` at the top of `.zshrc` and `zprof` at the
end.

## `Esc` takes a moment to leave insert mode

With the default NEX engine, `Esc` leaves insert mode after
`ZVM_ESCAPE_KEYTIMEOUT` (0.03 seconds). With Zsh's own ZLE engine, it
waits the whole `ZVM_KEYTIMEOUT` (0.4 seconds), because ZLE can't tell
`Esc` from the start of an arrow key's escape sequence any sooner.

Check that you haven't switched to the ZLE engine
(`ZVM_READKEY_ENGINE=$ZVM_READKEY_ENGINE_ZLE`). See
[Readkey Engine](/reference/configuration#readkey-engine).

## A new prompt starts in normal mode

By default a new line starts in the mode the last one ended in. To always
start in insert mode:

```zsh
function zvm_config() {
  ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
}
```

Set it in `zvm_config`, which runs when the plugin loads: the
`$ZVM_MODE_*` values aren't defined before that.

## The cursor shape is wrong, or odd characters appear

Some terminals don't support changing the cursor shape, or need the
plugin told which terminal they are. See
[Customize the cursor](./custom-cursor-style) for `ZVM_TERM`, or turn
cursor styles off:

```zsh
ZVM_CURSOR_STYLE_ENABLED=false
```

## Yank and paste don't use the system clipboard

Copying to the system clipboard is off by default, so `yy`, `yw`... don't
reach it. Turn it on with:

```zsh
ZVM_SYSTEM_CLIPBOARD_ENABLED=true
```

`p` and `P` always paste from Zsh's own buffer; paste from the system
clipboard with `gp` and `gP`. Since v0.13.0 there is also the `"+`
register (`"+yy`, `"+p`), which uses the clipboard even with the option
off, and OSC 52 for copying over SSH. See
[Use the system clipboard](./system-clipboard).

## A key or command does something unexpected

Ask what it runs and who defined it, an extension, your `.zshrc` or
zsh-vi-mode:

```zsh
zvm_whence vicmd w      # the w key of normal mode
zvm_whence :Upper       # a : command
```

To see what each key runs as you type, turn on the key trace in a shell
and follow the log in another one:

```zsh
ZVM_DEBUG=true
tail -f ${TMPDIR:-/tmp}/zvm-debug.log
```

If an extension may be the cause, start without any of them, then bring
them back half at a time:

```zsh
ZVM_DISABLED_EXTENSIONS=(all)   # in your .zshrc
```

See [Extensions](./extensions).

## Still stuck?

[Open an issue](https://github.com/jeffreytse/zsh-vi-mode/issues/new) and
include the output of this command, run in the shell where the problem
happens:

```zsh
zvm_system_report
```

It lists your Zsh, terminal, plugin version, readkey engine and the
options you changed, which is usually what's needed to reproduce the
problem.
