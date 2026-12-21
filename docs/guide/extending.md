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
| Expressions for the `=` register (`"=`, `Ctrl-R =` on the `:` line) | `ZVM_EXPRESSION_FUNC`; `zvm_register_expression` to read one |
| Where `:cd` goes, or a widget that changes the directory | `ZVM_CD_FUNC`; `zvm_cd` |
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

Use only the [public API](/reference/api), and name everything as below.

### Naming

An extension runs in the user's shell, next to their own functions and
other plugins, and zsh has one namespace for all of them: a function or a
global variable with the same name as another one silently replaces it.
So name everything that outlives a call after your extension:

| What | Name | Example (an extension called `myext`) |
| --- | --- | --- |
| Functions and widgets | the name of the extension, `_`, lower case | `myext_setup`, `myext_fix` |
| Settings for its users | the name in capitals, `_`, upper case | `MYEXT_STYLE`, `MYEXT_RULES` |
| Its own state between calls | the same as settings | `MYEXT_MARKED` |
| Everything else | `local`, inside the function | `local word=$1` |

- Never use `zvm_...` or `ZVM_...`: they belong to zsh-vi-mode and its
  packs, which may add any name there.
- Declare globals with `typeset -g` (`typeset -ga` for an array), so they
  are global even when your file is sourced from inside a function, as
  the extensions directory and the packs are.
- Let the user set a setting before or after loading your extension:
  give a default only when it isn't set (`: ${MYEXT_STYLE:=bold}`), and
  add your own items to a list rather than set it, so that
  `MYEXT_RULES+=(...)` in a `.zshrc` keeps them:

  ```zsh
  typeset -ga MYEXT_RULES
  () {
    local rule
    for rule in 'one' 'two'; do
      (( ${MYEXT_RULES[(Ie)$rule]} )) || MYEXT_RULES+=("$rule")
    done
  }
  ```

The [example extensions](/guide/example-extensions) follow these rules:
`danger_check`, `DANGER_RULES`, `DANGER_STYLE`.

Test it in real zsh sessions, as zsh-vi-mode tests itself: see
[Testing Your Extension](/guide/testing-extensions). Then share it: see
[Extensions](/extensions).
