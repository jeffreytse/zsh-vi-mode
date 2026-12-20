---
title: "Packs"
description: "Extensions that come with zsh-vi-mode, loaded when you turn them on: argument text objects, exchange, replace with a register, arithmetic, case conversion and keyword cycling."
---

# Packs

<!--@include: ../../README.md#packs-->

Each pack is a complete extension, under a hundred lines, and shows a
part of the [public API](/reference/api), like the
[example extensions](/guide/example-extensions):

| Pack | What it shows |
| --- | --- |
| [argument](#argument) | text objects |
| [exchange](#exchange) | an operator keeping state, highlights |
| [replace](#replace) | an operator, the registers |
| [calc](#calc) | an operator changing text |
| [case](#case) | several operators, one function |
| [switch](#switch) | a keyword switch handler, driven by data |

## argument: text objects for arguments {#argument}

`ia` is an argument of the command, as the shell splits it: in
`echo "hello world" 'a b'`, `cia` on `hello` changes all of
`"hello world"`. `aa` takes the space after it too, so `daa` deletes an
argument. They work with every operator (`yia`, `gUia`, `cxia`...) and in
visual mode (`via`).

It shows text objects: widgets that select text by setting `MARK` and
`CURSOR`, bound in operator pending mode (`viopp`) and visual mode. The
shell's own parser (`${(z)}`) does the hard part.

<<< ../../packs/argument/argument.plugin.zsh

## exchange: swap two pieces of text {#exchange}

`cxiw` on `foo` marks it, highlighted; `cxiw` on `bar` swaps them:
`cp foo bar` becomes `cp bar foo`. `cxx` does it on lines, `cxc` forgets
the text marked. As vim-exchange does.

It shows an operator that keeps state between two uses, and the
`line_change` and `line_init` hooks forgetting it when it no longer
holds.

<<< ../../packs/exchange/exchange.plugin.zsh

## replace: replace text with a register {#replace}

`gr{motion}` replaces text with a register, as Vim's ReplaceWithRegister
does: `griw`, `"agriw`, `grr`, and `gr` in visual mode. The register
keeps its text, so you can replace again and again.

It shows `zvm_define_operator` and the register API (`zvm_register_name`,
`zvm_register_get`); `.` repeats it, with the same register.

<<< ../../packs/replace/replace.plugin.zsh

## calc: work out arithmetic {#calc}

`g={motion}` replaces each arithmetic expression of a motion or text
object with its value: `g=iW` on `bs=1024*64` gives `bs=65536`, and `g==`
works out the whole line (`sleep $((60*15))` becomes `sleep $((900))`).
With a `.` or a `/`, it keeps decimals (`7/2` gives `3.5`).

It shows an operator that changes text (`zvm_define_operator`), with `.`
repeating it. Only numbers and operators are evaluated, so no command can
run.

<<< ../../packs/calc/calc.plugin.zsh

## case: convert names {#case}

`crs`, `crc`, `crk` and `cru`, followed by a motion, convert names to
snake_case, camelCase, kebab-case and UPPER_CASE: `cruiw` on `myApiKey`
gives `MY_API_KEY`, and `crkiW` on `--dry_run` gives `--dry-run`.

It shows several operators sharing one function, which tells them apart
by their keys (`ZVM_OP_KEYS`).

<<< ../../packs/case/case.plugin.zsh

## switch: words with Ctrl-A {#switch}

Without it, `Ctrl-A` and `Ctrl-X` in normal mode add to numbers only, as in
Vim and Neovim. With it, they also switch the word under the cursor:

- booleans: `true` → `false`, `yes` → `no`, `on` → `off`;
- operators: `&&` → `||`, `==` → `!=`, `and` → `or`, `+` → `-` → `*` → `/`;
- weekdays and months, in full or in three letters: `Monday` → `Tuesday`,
  `Jan` → `Feb`;
- words often switched in commands: `GET` → `POST` → `PUT`, `dev` →
  `staging` → `prod`, `debug` → `info` → `warn`, `start` → `stop`…

Each is a group of words in `ZVM_SWITCH_GROUPS`, which `Ctrl-A` goes through in
order and round. The case is kept, and so are the dashes of an option
(`--no` → `--yes`).

Add groups of your own in your `.zshrc`. They come before its own, and the
first group with the word is the one it switches in, so one of yours can
also change one of its own:

```zsh
ZVM_SWITCH_GROUPS+=('red green blue' 'dev test staging prod')
```

Its own groups are added when it is loaded, as zsh-vi-mode starts. To take
some out (here `y`/`n` and `t`/`f`), do it then:

```zsh
zvm_after_init_commands+=('ZVM_SWITCH_GROUPS=(${ZVM_SWITCH_GROUPS:#(y n|t f)})')
```

It shows a handler for the keyword switches (`zvm_switch_keyword_handlers`),
which works with counts and `.` like the numbers.

<<< ../../packs/switch/switch.plugin.zsh
