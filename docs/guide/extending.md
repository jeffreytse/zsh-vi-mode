---
title: "Extending zsh-vi-mode"
description: "Write your own widgets, keys, : commands, text objects, keyword switches and background jobs, and package them as an extension."
---

# Extending zsh-vi-mode

zsh-vi-mode is built to be extended, from a few lines in your `.zshrc` to
an extension others install. Everything here uses the
[public API](/reference/api), which only changes in a breaking way in a
major release.

| To add | Use |
| --- | --- |
| A key that runs your code | a widget and a key: `zvm_define_widget`, `zvm_bindkey` |
| A motion or a text object for `c`, `d`, `y` | a widget bound in `viopp` (and `visual`) |
| An operator, such as `gc{motion}` | `zvm_define_operator` |
| A key that `.` repeats | `zvm_repeatable` in its widget |
| A `:` command, with a range, `!` and arguments | `zvm_define_command` |
| Text from or into a register, or the one named (`"x`) | `zvm_register_get`, `zvm_register_set`, `zvm_register_name` |
| Something to run when zsh-vi-mode starts, the mode changes, or a line starts, changes or is accepted | the hooks |
| A new kind of keyword for `Ctrl-A`/`Ctrl-X` | `zvm_switch_keyword_handlers` |
| Slow work, such as an AI tool | `zvm_async` |

## Widgets and keys

<!--@include: ../../README.md#custom-widgets-->

## `:` commands

<!--@include: ../../README.md#custom-commands-->

## Hooks

The hooks run your code when zsh-vi-mode starts, around the normal mode
keybindings, and around each change of vi mode: see
[Run commands after init](/how-to/execute-extra-commands) and the
[list of hooks](/reference/api).

## Keyword switches

<!--@include: ../../README.md#keyword-switch-handlers-->

## Slow commands in the background

<!--@include: ../../README.md#async-->

## Packaging an extension

<!--@include: ../../README.md#extensions-->

Name your functions and widgets after your extension (`myext_...`), never
`zvm_...`, which belongs to zsh-vi-mode, and use only the
[public API](/reference/api).

Test it in real zsh sessions, as zsh-vi-mode tests itself: see
[Testing Your Extension](/guide/testing-extensions). Then share it: see
[Extensions](/extensions).
