---
title: "Example Extensions"
description: "Complete zsh-vi-mode extensions to read, use and start from: an AI fixing your command line, a risky-command warning, sudo before the line, and capturing a command's output."
---

# Example Extensions

Four small, complete extensions, each useful on its own and each showing a
different part of the [public API](/reference/api). None is longer than a
hundred lines. They come with zsh-vi-mode, in
[`examples/`](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples),
and are tested with it. The [packs](/guide/packs) are complete extensions
too, with more of the API: operators, text objects and keyword switches.

| Extension | What it does | What it shows |
| --- | --- | --- |
| [ai](#ai) | `gA` fixes the command line with an AI; `:Ai` writes one | a background job (`zvm_async`), a `:` command |
| [danger](#danger) | warns about `rm -rf`, `git push --force`… as you type | the `line_change` hook, highlights |
| [sudo](#sudo) | `gS` puts `sudo` before the line, or takes it away | a widget, `.` to repeat |
| [capture](#capture) | `:Capture` keeps the output of the line in a register | a named background job, writing a register |

To try one, copy its directory into the extensions directory, or `source`
its file in your `.zshrc`:

```zsh
cp -r examples/sudo ~/.config/zsh-vi-mode/extensions/
```

Each one follows the same plan, which is a good one for yours too:

- everything is named after the extension (`sudo_*`, `DANGER_RULES`),
  so it doesn't clash with other extensions (see
  [Naming](/guide/extending#naming));
- the work is done in a setup function, which zsh-vi-mode calls once it
  has started (see [Extending zsh-vi-mode](/guide/extending));
- the setup checks that the API it needs is there, and fails with a
  message otherwise.

## ai: an AI on your command line {#ai}

`gA` (in normal mode) asks an AI to fix the command line: a typo, a wrong
option, a missing quote. `:Ai find files over 1G here` asks it to write
one. The answer replaces the line for you to read, never run; `u` undoes
it. It works with any AI command line tool reading a prompt on its input
(`llm`, `claude -p`, `ollama run`...), the first one found or
`AI_COMMAND`.

It shows `zvm_async`: the AI runs in the background, the shell keeps
working, and a callback puts the answer in the line. The job has a name
(`-n ai`), so asking again replaces it. And `zvm_define_command` for
`:Ai`, with what follows it in `ZVM_EX_ARGS`.

<<< ../../examples/ai/ai.plugin.zsh

## danger: risky commands, before you press Enter {#danger}

The risky part of the line is highlighted as you type it, with a warning
under it: `rm -rf`, `git push --force`, `git reset --hard`, `git clean -f`,
`chmod 777`, `dd of=/dev/...`, `mkfs`. Add your own rules to
`DANGER_RULES`, a zsh pattern and its warning.

It shows the `line_change` hook, which runs whenever the text of the line
has changed, and `region_highlight`: zle moves highlights as the text
changes, so the extension finds its own by their style.

<<< ../../examples/danger/danger.plugin.zsh

## sudo: put sudo before the line {#sudo}

`gS` (in normal mode) puts `sudo` before the line, or takes it away. On
an empty line, it brings back the last command with `sudo`, for when it
said "Permission denied".

It shows the simplest extension there is: a widget
(`zvm_define_widget`), a key (`zvm_bindkey`), and `zvm_repeatable` so
`.` does it again.

<<< ../../examples/sudo/sudo.plugin.zsh

## capture: keep a command's output {#capture}

`:Capture` runs the command line and keeps what it prints in the unnamed
register, so `p` puts it into the next command (`git rev-parse --short
HEAD`, then `git show ` and `p`). `:Capture a` keeps it in register `a`.

It shows a `:` command (`zvm_define_command`), a background job of its
own name (`zvm_async -n`), so it never cancels another extension's, and
writing a register (`zvm_register_set`).

<<< ../../examples/capture/capture.plugin.zsh
