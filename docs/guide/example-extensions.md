---
title: "Example Extensions"
description: "Ten complete zsh-vi-mode extensions to use and start from: an AI fixing your command line, a risky-command warning, argument text objects, exchange, replace with a register, sudo, arithmetic, case conversion, keyword cycling and capturing a command's output."
---

# Example Extensions

Ten small, complete extensions, each useful on its own and each showing a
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
| [calc](#calc) | `g={motion}` replaces arithmetic with its value | an operator changing text |
| [case](#case) | `crs`, `crc`, `crk`, `cru` convert names to snake_case, camelCase… | several operators, one function |
| [toggle](#toggle) | `Ctrl-A`/`Ctrl-X` cycle `GET`→`POST`, `dev`→`staging`… | a keyword switch handler |
| [capture](#capture) | `:Capture` keeps the output of the line in a register | a named background job, writing a register |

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

## calc: work out arithmetic {#calc}

`g={motion}` replaces each arithmetic expression of a motion or text
object with its value: `g=iW` on `bs=1024*64` gives `bs=65536`, and `g==`
works out the whole line (`sleep $((60*15))` becomes `sleep $((900))`).
With a `.` or a `/`, it keeps decimals (`7/2` gives `3.5`).

It shows an operator that changes text (`zvm_define_operator`), with `.`
repeating it. Only numbers and operators are evaluated, so no command can
run.

<<< ../../examples/calc/calc.plugin.zsh

## case: convert names {#case}

`crs`, `crc`, `crk` and `cru`, followed by a motion, convert names to
snake_case, camelCase, kebab-case and UPPER_CASE: `cruiw` on `myApiKey`
gives `MY_API_KEY`, and `crkiW` on `--dry_run` gives `--dry-run`.

It shows several operators sharing one function, which tells them apart
by their keys (`ZVM_OP_KEYS`).

<<< ../../examples/case/case.plugin.zsh

## toggle: cycle words with Ctrl-A {#toggle}

`Ctrl-A` and `Ctrl-X` in normal mode cycle words that are often switched
in commands: `GET` → `POST` → `PUT`, `dev` → `staging` → `prod`, `debug` →
`info` → `warn`, `start` → `stop`… The case is kept, and you add groups of
your own to `TOGGLE_GROUPS`.

It shows a handler for the keyword switches (`zvm_switch_keyword_handlers`),
which works with counts and `.` like the built-in ones.

<<< ../../examples/toggle/toggle.plugin.zsh

## capture: keep a command's output {#capture}

`:Capture` runs the command line and keeps what it prints in the unnamed
register, so `p` puts it into the next command (`git rev-parse --short
HEAD`, then `git show ` and `p`). `:Capture a` keeps it in register `a`.

It shows a `:` command (`zvm_define_command`), a background job of its
own name (`zvm_async -n`), so it never cancels another extension's, and
writing a register (`zvm_register_set`).

<<< ../../examples/capture/capture.plugin.zsh
