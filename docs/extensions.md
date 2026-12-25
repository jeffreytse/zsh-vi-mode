---
title: "Extensions"
description: "Find, install and share zsh-vi-mode extensions: keys, : commands, text objects and AI tools made by the community."
---

# Extensions

Extensions add keys, `:` commands, text objects, keyword switches and
more to zsh-vi-mode. Anyone can write one: see
[Extending zsh-vi-mode](/guide/extending).

## Installing one

Install an extension as any Zsh plugin, with your plugin manager, or
clone it into the extensions directory, which zsh-vi-mode loads when it
starts:

```zsh
git clone <repository> ~/.config/zsh-vi-mode/extensions/<name>
```

Update it the same way (`git pull`, or your plugin manager). To find out
what an extension changed, or which one causes a problem, see
[Use and write extensions](/how-to/extensions).

## Packs

These come with zsh-vi-mode and are tested with it. Turn them on by name,
with `ZVM_PACKS=(argument calc)`: see [Packs](/guide/packs).

| Pack | What it adds |
| --- | --- |
| [argument](/guide/packs#argument) | `ia`/`aa` text objects for the arguments of a command, quotes and all |
| [exchange](/guide/packs#exchange) | `cx{motion}` twice swaps two pieces of text, as vim-exchange |
| [replace](/guide/packs#replace) | `gr{motion}` replaces text with a register, as ReplaceWithRegister |
| [calc](/guide/packs#calc) | a calculator: `= 2*(3+4)` + Enter, the expression register (`"=2*21<CR>p`, `Ctrl-R =` on the `:` line), `g={motion}` replaces arithmetic with its value |
| [case](/guide/packs#case) | `crs`, `crc`, `crk`, `cru` convert names to snake_case, camelCase, kebab-case, UPPER_CASE |
| [jump](/guide/packs#jump) | `Ctrl-O`/`Ctrl-I` back and forward through directories, `gf` on a directory, `:cd {keywords}` to the best one you have been to (often and lately), with pick lists; optional `z`/`zi` commands with completion, and an import of your history |
| [label](/guide/packs#label) | `\s` and two characters jump anywhere on the line, through a label |
| [sort](/guide/packs#sort) | `gs{motion}` sorts words, a list's items (`--only=web,db,api`) or lines |
| [split](/guide/packs#split) | `gS` splits a long command into lines (after `\|`, `&&`, `\|\|`, `;`, or before each option with ` \`), and joins it back |
| [subword](/guide/packs#subword) | `\w`, `\b`, `\e` and `i\w`, `a\w`: the parts of a name (`myApiKey`, `user_id`, `--dry-run`) |
| [switch](/guide/packs#switch) | `Ctrl-A`/`Ctrl-X` also switch words: `true`→`false`, `&&`→`\|\|`, weekdays, months, `GET`→`POST`, `dev`→`staging`; dates and versions |

## Examples

These come with zsh-vi-mode too, as [examples](/guide/example-extensions)
to read and start from; install one as any other extension.

| Extension | What it adds |
| --- | --- |
| [ai](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/ai) | `gA` fixes the command line with an AI, `:Ai` writes one |
| [danger](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/danger) | warns about risky commands (`rm -rf`, `git push --force`...) as you type |
| [sudo](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/sudo) | `gS` puts `sudo` before the line, or takes it away |
| [capture](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/capture) | `:Capture` keeps the output of the command line in a register, to put in the next one |

## The list

Extensions made by the community, known to work with the current
zsh-vi-mode. Read an extension's code before you install it: it runs in
your shell.

| Extension | What it adds |
| --- | --- |
| *None yet: [add yours](#sharing-yours)!* | |

## Sharing yours

1. Publish it on GitHub, with the
   [`zsh-vi-mode-plugin`](https://github.com/topics/zsh-vi-mode-plugin)
   topic so others can find it.
2. Add it to the list above with a pull request: edit
   [`docs/extensions.md`](https://github.com/jeffreytse/zsh-vi-mode/edit/master/docs/extensions.md),
   with one line saying what it adds.
3. Show it in [Discussions](https://github.com/jeffreytse/zsh-vi-mode/discussions).

Missing an extension point for your idea? Ask for it in an
[issue](https://github.com/jeffreytse/zsh-vi-mode/issues/new).
