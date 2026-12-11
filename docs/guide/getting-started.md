---
title: Getting Started
description: Install zsh-vi-mode and edit your first command line the vi way, in about five minutes.
---

# Getting Started

This tutorial is for people trying zsh-vi-mode for the first time. You
will install it, switch between modes and use a few vi editing commands on
a real command line. You only need Zsh 5.3 or newer and Git.

## 1. Install the plugin

Clone the repository and load it from your `~/.zshrc`:

```shell
git clone https://github.com/jeffreytse/zsh-vi-mode.git $HOME/.zsh-vi-mode
echo 'source $HOME/.zsh-vi-mode/zsh-vi-mode.plugin.zsh' >> ~/.zshrc
```

Then open a new terminal, or run `exec zsh`.

::: tip Using a plugin manager?
zinit, Oh My Zsh, Antigen, Homebrew and others are covered in
[Installation](./installation). Use whichever you already have.
:::

## 2. Switch between modes

Type a command but don't press `Enter`:

```shell
echo "hello world"
```

You start in **insert mode**, with a beam (`|`) cursor. Press `ESC`: the
cursor becomes a block. You are now in **normal mode**, where keys are
commands instead of text.

Press `i` to go back to insert mode, then `ESC` again.

## 3. Move around

In normal mode, try:

- `0` to jump to the start of the line, `$` to the end
- `b` to go back one word, `w` to go forward one
- `fw` to jump to the next `w`

## 4. Change text

Put the cursor anywhere inside `"hello world"` and type `ci"`
(**c**hange **i**nside **"**). The text between the quotes is deleted and
you are in insert mode. Type `hi there` and press `ESC`.

Now type `cs"'` (**c**hange **s**urround `"` to `'`). The line becomes:

```shell
echo 'hi there'
```

Press `u` to undo it, and `ctrl-r` to redo it.

## 5. Edit in your editor

For long commands, press `vv` in normal mode. The line opens in `$EDITOR`
(for example Vim). Save and quit, and the edited line comes back to your
prompt.

## Next steps

- Make `jk` leave insert mode instead of `ESC`:
  [Change the escape key](/how-to/custom-escape-key)
- Copy to and paste from your system clipboard:
  [Use the system clipboard](/how-to/system-clipboard)
- See every key: [Keybindings](/reference/keybindings) and
  [Surround](/reference/surround)
