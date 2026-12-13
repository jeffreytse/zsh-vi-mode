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
| *Yours could be the first one.* | |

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
