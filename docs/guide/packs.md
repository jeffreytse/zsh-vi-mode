---
title: "Packs"
description: "Extensions that come with zsh-vi-mode, loaded when you turn them on: argument text objects, exchange, replace with a register, arithmetic, case conversion, directory jumps and keyword cycling."
---

# Packs

<!--@include: ../../README.md#packs-->

Each pack is a complete extension, and shows a part of the
[public API](/reference/api), like the
[example extensions](/guide/example-extensions). Its source is under its
section, folded:

| Pack | What it shows |
| --- | --- |
| [argument](#argument) | text objects |
| [exchange](#exchange) | an operator keeping state, highlights |
| [replace](#replace) | an operator, the registers |
| [calc](#calc) | line hooks, an operator, the expression register |
| [case](#case) | several keys, one widget, `.` |
| [jump](#jump) | keys, `:cd` (`ZVM_CD_FUNC`), zsh's `chpwd` hook |
| [label](#label) | a motion reading keys, labels drawn over the line |
| [sort](#sort) | an operator on part of a line and on lines |
| [split](#split) | a key changing the line with the shell's own parser, `.` |
| [subword](#subword) | motions, an inclusive one after an operator |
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

::: details Source: packs/argument/argument.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/argument/argument.plugin.zsh)

<<< ../../packs/argument/argument.plugin.zsh
:::

## exchange: swap two pieces of text {#exchange}

`cxiw` on `foo` marks it, highlighted; `cxiw` on `bar` swaps them:
`cp foo bar` becomes `cp bar foo`. `cxx` does it on lines, `cxc` forgets
the text marked. As vim-exchange does.

It shows an operator that keeps state between two uses, and the
`line_change` and `line_init` hooks forgetting it when it no longer
holds.

::: details Source: packs/exchange/exchange.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/exchange/exchange.plugin.zsh)

<<< ../../packs/exchange/exchange.plugin.zsh
:::

## replace: replace text with a register {#replace}

`gr{motion}` replaces text with a register, as Vim's ReplaceWithRegister
does: `griw`, `"agriw`, `grr`, and `gr` in visual mode. The register
keeps its text, so you can replace again and again.

It shows `zvm_define_operator` and the register API (`zvm_register_name`,
`zvm_register_get`); `.` repeats it, with the same register.

::: details Source: packs/replace/replace.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/replace/replace.plugin.zsh)

<<< ../../packs/replace/replace.plugin.zsh
:::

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

::: details Source: packs/calc/calc.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/calc/calc.plugin.zsh)

<<< ../../packs/calc/calc.plugin.zsh
:::

## case: convert names {#case}

`crs`, `crc`, `crk` and `cru` convert the name under the cursor to
snake_case, camelCase, kebab-case and UPPER_CASE: `cru` on `myApiKey`
gives `MY_API_KEY`, and `crk` on `--dry_run` gives `--dry-run`. `.`
repeats it: `crs` then `w.` converts the next name too.

It shows several keys sharing one widget, which tells them apart by the
keys typed, and `zvm_repeatable` for `.`.

::: details Source: packs/case/case.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/case/case.plugin.zsh)

<<< ../../packs/case/case.plugin.zsh
:::

## jump: go to the directories you use {#jump}

Directories from normal mode and `:cd`, the line being typed kept:

- `Ctrl-O` and `Ctrl-I` go back and forward through the directories of the
  shell, as Vim's jump list (`3 Ctrl-O`: three back). Going to a new one
  drops those after where you were, as in Vim.
- `gf` goes to the directory under the cursor; on a file, it opens it with
  `$EDITOR`, as Vim's `gf`.
- `:cd {keywords}` goes to the best directory you have been to whose path
  has the keywords in order, the last one in its name: `:cd proj api` goes
  to `~/work/project/api`. Best is most used, and lately: the last hour
  counts four times, the last day twice. The keywords match whatever their
  case, unless one has a capital; a `/` in the last one matches the last
  parts of the path (`:cd project/api`). A directory that exists is gone to
  as it is.
- `:cd` alone picks one of them (HOME first, then the best), `:cd -` one of
  the latest, `:cd ..` one of the parents.

Picking uses [fzf](https://github.com/junegunn/fzf) when it is installed,
or the command in `ZVM_JUMP_FILTER` (it reads the directories, one a line,
and prints the one picked); else a numbered list shows under the line,
and its key goes there.

The directories are kept in a file, a line each, as you go to them (with
`cd` too; in the background, so that a `cd` never waits on it). Their ranks shrink as they add up, so that directories not used
any more are forgotten; one that is gone is forgotten when found.

| Option | Default | |
| --- | --- | --- |
| `ZVM_JUMP_FILE` | `~/.local/share/zsh-vi-mode/jump` | where the directories are kept (under `XDG_DATA_HOME` when set) |
| `ZVM_JUMP_FILTER` | fzf's, when installed | the command picking a directory |
| `ZVM_JUMP_IGNORE` | none | patterns of directories not kept, e.g. `('/tmp/*' '*/node_modules/*')`; HOME and `/` never are |
| `ZVM_JUMP_COMMAND` | none | shell commands to define, e.g. `z` (see below) |

At the prompt, `ZVM_JUMP_COMMAND=z` defines two commands:

- `z proj api` goes to the best directory for the keywords. Otherwise `z`
  works as `cd`: `z` alone goes home, and `z dir`, `z ..`, `z -` and
  `z -P dir` are `cd`'s. `cd` itself is left as it is.
- `zi [keywords]` picks one of the directories (of those the keywords
  match), best first.
- `Tab` after `z` completes the directories `cd` would, then the best
  ones for the word.

Coming from another tool, add its history once: `zvm_jump_import file`
reads `path|rank|time` lines (the format of a common data file), and
`zvm_jump_import -` reads `score path` lines from its input, such as a
tool's list of directories with their scores. Ranks add up, and
directories that are gone are left out.

It shows keys bound in normal mode, `:cd`'s `ZVM_CD_FUNC` (it gets the
arguments and chooses the directory) with `zvm_cd`, and zsh's `chpwd`
hook.

::: details Source: packs/jump/jump.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/jump/jump.plugin.zsh)

<<< ../../packs/jump/jump.plugin.zsh
:::

## label: jump with two characters and a label {#label}

`<Leader>s` (`\s` by default) and two characters: every place where they
are gets a label, a letter shown over its first character; type it to
jump there. With one place only, it jumps at once; Esc or another key
goes nowhere. The places nearest the cursor, on both sides, get the
first labels.

It's for long commands, a pasted URL or a command on several lines, where
`f` and `t` take a few tries. After an operator it goes up to the place,
without it, as Vim's `/` does (`d\sma`), and in visual mode it moves the
selection.

| Option | Default | |
| --- | --- | --- |
| `ZVM_LABEL_KEYS` | `asdfghjklqwertyuiopzxcvbnm` | the labels, in order |
| `ZVM_LABEL_STYLE` | `fg=black,bg=yellow,bold` | how the labels are highlighted |

It shows a motion that reads keys and draws over the line for a moment:
labels written in the line and highlighted, the line put back before it
returns.

::: details Source: packs/label/label.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/label/label.plugin.zsh)

<<< ../../packs/label/label.plugin.zsh
:::

## sort: sort words, lists and lines {#sort}

`gs{motion}` sorts the text of a motion: the words of a part of a line,
the items of a list (with a comma), or lines. `gss` sorts the words of
the line, and `gs` in visual mode the selection:

```zsh
apt install zsh git curl      # gs$ on zsh
apt install curl git zsh
deploy --only=web,db,api      # gsiW
deploy --only=api,db,web
```

Words are the shell's (a quoted one is one), and the blanks between
them stay where they are: only their order changes. A name and `=`
before a list stay in front. Lines are sorted as Vim's `:sort` does
(`gsip`, `3gss`). `.` repeats it.

`ZVM_SORT_FLAGS` sets how: by character codes by default, as Vim's
`:sort`; `i` ignores case, `n` sorts by the numbers in them (`x2` before
`x10`), or both (`in`). `ZVM_SORT_KEY` sets another key than `gs`, needed
with the surround keys on `gs` (`ZVM_VI_SURROUND_PREFIX=gs`).

It shows an operator working on a part of a line and on lines.

::: details Source: packs/sort/sort.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/sort/sort.plugin.zsh)

<<< ../../packs/sort/sort.plugin.zsh
:::

## split: split a command into lines {#split}

`gS` in normal mode splits a long command into lines, and on a line of a
split command, joins it back into one. Each press works on the line of
the cursor:

- a line with `|`, `|&`, `&&` or `||` at its top is split after each of
  them, where the shell goes on without a `\`; `;` ends a line:

  ```zsh
  find . -name '*.log' | xargs grep -l error && echo found
  # gS
  find . -name '*.log' |
    xargs grep -l error &&
    echo found
  ```

- a line of one command is split before each option, a `\` ending the
  line before:

  ```zsh
  docker run --rm -it -v "$PWD":/src -w /src node:22 npm test
  # gS
  docker run \
    --rm \
    -it \
    -v "$PWD":/src \
    -w /src node:22 npm test
  ```

What is in `( )`, `{ }`, `$( )` and quotes is never split, and the text
is kept as it is: the line is only cut. `.` repeats it, `u` undoes it.
`ZVM_SPLIT_INDENT` (default `2`) is the spaces before a line going on.

It shows a key changing the line, with the shell's own parser
(`${(z)}`) finding the words, and `zvm_repeatable` for `.`.

::: details Source: packs/split/split.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/split/split.plugin.zsh)

<<< ../../packs/split/split.plugin.zsh
:::

## subword: the parts of a name {#subword}

`\w`, `\b` and `\e` move by the parts of a name, as `w`, `b` and `e` do
by words: in `myApiKey`, `user_id`, `--dry-run` or `HTTPServer`, each
part (`my`, `Api`, `Key`...) is one. `i\w` is a part and `a\w` a part
with the `_` or `-` next to it, so `ci\w` on `Api` changes only `Api`,
and `da\w` on `id` of `user_id` leaves `user`. They take a count and work
after every operator (`d\w`, `c\e`, `gUi\w`) and in visual mode.

The keys start with the leader key (`<Leader>w`...), `\` by default as
in Vim, which leaves it free: with `ZVM_LEADER=' '` (set in
`zvm_config`) they are `Space w`, `Space b`, `Space e`, and `i Space w`.

It shows motions: widgets that move the cursor, bound in normal, visual
and operator pending mode, and an inclusive one (`\e`) that sets the
region after an operator, as a text object does.

::: details Source: packs/subword/subword.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/subword/subword.plugin.zsh)

<<< ../../packs/subword/subword.plugin.zsh
:::

## switch: words with Ctrl-A {#switch}

Without it, `Ctrl-A` and `Ctrl-X` in normal mode add to numbers only, as in
Vim and Neovim. With it, they also switch the word under the cursor:

- booleans: `true` → `false`, `yes` → `no`, `on` → `off`;
- operators: `&&` → `||`, `==` → `!=`, `and` → `or`, `+` → `-` → `*` → `/`;
- weekdays and months, in full or in three letters: `Monday` → `Tuesday`,
  `Jan` → `Feb`;
- words often switched in commands: `GET` → `POST` → `PUT`, `dev` →
  `staging` → `prod`, `debug` → `info` → `warn`, `start` → `stop`…
- dates (`YYYY-MM-DD`), by the calendar, the part under the cursor:
  `2026-12-31` → `2027-01-01` on the day, `2027-01-31` → `2027-02-28` on
  the month;
- versions (`major.minor.patch`, with a `v`, `-rc.1` or `+build` or
  not), as a release goes: `v1.2.3` → `v1.3.0` on the `2` (the parts after
  it start again at 0); `Ctrl-X` changes only the part under the cursor.

A count goes on with the same part (`3 Ctrl-A` on the day: three days
on). An address such as `10.0.0.5` is left to the numbers, as before.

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

::: details Source: packs/switch/switch.plugin.zsh
[On GitHub](https://github.com/jeffreytse/zsh-vi-mode/blob/master/packs/switch/switch.plugin.zsh)

<<< ../../packs/switch/switch.plugin.zsh
:::
