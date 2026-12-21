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
| [calc](#calc) | line hooks, an operator, the expression register |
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

## calc: a calculator on the command line {#calc}

A line starting with `=` and a space is worked out when you press Enter,
instead of run. Its result is printed under it, and shown as you type:

```zsh
= 2*(3+4)            # 14
= *2                 # 28: an operator first goes on from the last result
= _ / 3              # 9.33333333333333: _ (or ans) is the last result
= sqrt(2)^10         # 32: ^ is a power; sqrt, sin, log, floor... pi, e
= 1_000_000 / 7      # 142857.142857143
= 200 + 10%          # 220 (15% of 80 -> 12, 80 - 25% -> 60, 7 % 2 -> 1)
= [#16] 255          # 16#FF ([##16] 255 -> FF, [#_] 1234567 -> 1_234_567)
```

With a `/`, a decimal point or a function, it works with decimals (`7/2`
gives `3.5`). The line stays in the history as you typed it. Only numbers,
operators and math functions are worked out, so no command can run; a
space after `=` is required, so `=cmd` stays zsh's.

It works out Vim's expression register too. In normal mode, `"=` reads
an expression on the line below, as `:` does (Up and Down for the ones
before, Esc cancels, Enter on nothing works out the last one again), and
its value is the register for the next command: `"=2*21<CR>p` puts `42`
(`P`, and `p` in visual mode, too). On the `:` line, `Ctrl-R =2*21<CR>`
puts `42` in it, as in Vim. Insert mode's `Ctrl-R` stays what it is (a
history search such as fzf's).

For Vim's `Ctrl-R {register}` in insert mode too (`Ctrl-R =2*21<CR>`
inserts `42`, `Ctrl-R a` register `a`, `Ctrl-R +` the clipboard), bind
it yourself:

```zsh
function insert_register() {
  local key= REPLY= reply=
  zle -M '"'
  read -k 1 key || return
  zle -M ''
  if [[ $key == = ]]; then
    zvm_register_expression || return
  fi
  zvm_register_get "$key" 2>/dev/null || return
  LBUFFER+=$REPLY
}
function bind_insert_register() {
  zvm_define_widget insert_register
  zvm_bindkey viins '^R' insert_register
}
zvm_after_init_commands+=(bind_insert_register)
```

This takes `Ctrl-R` from the history search. A plugin that binds it
later (fzf loaded after zsh-vi-mode, or with a plugin manager's lazy
loading) takes it back: run `bind_insert_register` after that plugin, and
give its search another key, e.g.
`bindkey -M viins '^F' fzf-history-widget`.

In normal mode, `g={motion}` replaces each piece of arithmetic of a motion
or text object with its value: `g=iW` on `bs=1024*64` gives `bs=65536`,
and `g==` works out the whole line (`sleep $((60*15))` becomes
`sleep $((900))`). `.` repeats it.

With [numbat](https://numbat.dev/) or
[qalc](https://qalculate.github.io/) installed, an expression that isn't
plain arithmetic goes to it, for units, conversions and more. The result
shows as you type too, worked out in the background. After Enter, numbat
shows the expression as it read it and the dimension of the result:

```
$ = 5 tons * 10m/s^2

  5 tonne × 10 metre / second²

    = 50 ton·m/s²    [Force]

$ = _ * 120ft -> kWh

  (50 tonne × metre / second²) × 120 foot ➞ kilowatthour

    = 0.508 kWh    [Energy or Torque]
```

No quotes are needed: a `=` line never goes to the shell. numbat comes
first, as it says when it doesn't know a name where qalc guesses one.
Currencies (`= 7.25$ per hour * 40h/week to EUR/year`) make them fetch
exchange rates.

| Option | Default | |
| --- | --- | --- |
| `ZVM_CALC_ENGINE` | `auto` | `auto` (zsh, then numbat, else qalc), `zsh`, `numbat` or `qalc` |
| `ZVM_CALC_REGISTER` | empty | a register for each result of a `=` line too, e.g. `+` |
| `ZVM_CALC_DELAY` | `0.1` | seconds typing stops before the preview asks numbat or qalc (`0`: at once, one at a time) |

It shows the line hooks (`line_change`, `line_init`, `line_finish`) with
zsh's own hooks (`zshaddhistory`, `precmd`), an operator
(`zvm_define_operator`), and the expression register
(`ZVM_EXPRESSION_FUNC`).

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
