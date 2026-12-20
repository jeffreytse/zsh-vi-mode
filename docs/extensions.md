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

## The list

Extensions known to work with the current zsh-vi-mode. Read an
extension's code before you install it: it runs in your shell.

| Extension | What it adds |
| --- | --- |
| [ai](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/ai) | `gA` fixes the command line with an AI, `:Ai` writes one (an [example](/guide/example-extensions#ai), comes with zsh-vi-mode) |
| [danger](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/danger) | warns about risky commands (`rm -rf`, `git push --force`...) as you type (an [example](/guide/example-extensions#danger), comes with zsh-vi-mode) |
| [argument](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/argument) | `ia`/`aa` text objects for the arguments of a command, quotes and all (an [example](/guide/example-extensions#argument), comes with zsh-vi-mode) |
| [exchange](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/exchange) | `cx{motion}` twice swaps two pieces of text, as vim-exchange (an [example](/guide/example-extensions#exchange), comes with zsh-vi-mode) |
| [replace](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/replace) | `gr{motion}` replaces text with a register, as ReplaceWithRegister (an [example](/guide/example-extensions#replace), comes with zsh-vi-mode) |
| [sudo](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/sudo) | `gS` puts `sudo` before the line, or takes it away (an [example](/guide/example-extensions#sudo), comes with zsh-vi-mode) |
| [calc](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/calc) | `g={motion}` replaces arithmetic with its value (`1024*64` → `65536`) (an [example](/guide/example-extensions#calc), comes with zsh-vi-mode) |
| [case](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/case) | `crs`, `crc`, `crk`, `cru` convert names to snake_case, camelCase, kebab-case, UPPER_CASE (an [example](/guide/example-extensions#case), comes with zsh-vi-mode) |
| [toggle](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/toggle) | `Ctrl-A`/`Ctrl-X` cycle words such as `GET`→`POST` and `dev`→`staging` (an [example](/guide/example-extensions#toggle), comes with zsh-vi-mode) |
| [capture](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples/capture) | `:Capture` keeps the output of the command line in a register, to put in the next one (an [example](/guide/example-extensions#capture), comes with zsh-vi-mode) |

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
