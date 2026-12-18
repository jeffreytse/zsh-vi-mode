---
title: "Example Extensions"
description: "Six complete zsh-vi-mode extensions to use and start from: an AI fixing your command line, a risky-command warning, argument text objects, exchange, replace with a register, and sudo."
---

# Example Extensions

Six small, complete extensions, each useful on its own and each showing a
different part of the [public API](/reference/api). None is longer than a
hundred lines. They come with zsh-vi-mode, in
[`examples/`](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples),
and are tested with it.

| Extension | What it does | What it shows |
| --- | --- | --- |
| [ai](#ai) | `gA` fixes the command line with an AI; `:Ai` writes one | a background job (`zvm_async`), a `:` command |
| [danger](#danger) | warns about `rm -rf`, `git push --force`… as you type | the `line_change` hook, highlights |
| [argument](#argument) | `cia`, `daa`: the arguments of a command, quotes and all | text objects |
| [exchange](#exchange) | `cx{motion}` twice swaps two pieces of text | an operator keeping state, highlights |
| [replace](#replace) | `gr{motion}` replaces text with a register | an operator, the registers |
| [sudo](#sudo) | `gS` puts `sudo` before the line, or takes it away | a widget, `.` to repeat |

To try one, copy its directory into the extensions directory, or `source`
its file in your `.zshrc`:

```zsh
cp -r examples/argument ~/.config/zsh-vi-mode/extensions/
```

Each one follows the same plan, which is a good one for yours too:

- everything is named after the extension (`exchange_*`), so it doesn't
  clash with other extensions;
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

## argument: text objects for arguments {#argument}

`ia` is an argument of the command, as the shell splits it: in
`echo "hello world" 'a b'`, `cia` on `hello` changes all of
`"hello world"`. `aa` takes the space after it too, so `daa` deletes an
argument. They work with every operator (`yia`, `gUia`, `cxia`...) and in
visual mode (`via`).

It shows text objects: widgets that select text by setting `MARK` and
`CURSOR`, bound in operator pending mode (`viopp`) and visual mode. The
shell's own parser (`${(z)}`) does the hard part.

<<< ../../examples/argument/argument.plugin.zsh

## exchange: swap two pieces of text {#exchange}

`cxiw` on `foo` marks it, highlighted; `cxiw` on `bar` swaps them:
`cp foo bar` becomes `cp bar foo`. `cxx` does it on lines, `cxc` forgets
the text marked. As vim-exchange does.

It shows an operator that keeps state between two uses, and the
`line_change` and `line_init` hooks forgetting it when it no longer
holds.

<<< ../../examples/exchange/exchange.plugin.zsh

## replace: replace text with a register {#replace}

`gr{motion}` replaces text with a register, as Vim's ReplaceWithRegister
does: `griw`, `"agriw`, `grr`, and `gr` in visual mode. The register
keeps its text, so you can replace again and again.

It shows `zvm_define_operator` and the register API (`zvm_register_name`,
`zvm_register_get`); `.` repeats it, with the same register.

<<< ../../examples/replace/replace.plugin.zsh

## sudo: put sudo before the line {#sudo}

`gS` (in normal mode) puts `sudo` before the line, or takes it away. On
an empty line, it brings back the last command with `sudo`, for when it
said "Permission denied".

It shows the simplest extension there is: a widget
(`zvm_define_widget`), a key (`zvm_bindkey`), and `zvm_repeatable` so
`.` does it again.

<<< ../../examples/sudo/sudo.plugin.zsh
