---
layout: home
title: Zsh Vi Mode
titleTemplate: Vim keybindings for the Zsh command line
description: zsh-vi-mode is a pure-Zsh plugin that gives your command line a near-native vi(vim) mode, with surrounds, text objects, a system clipboard and more.

hero:
  name: Zsh Vi Mode
  text: Edit your Zsh command line like it's Vim
  tagline: Text objects, surround, visual block, the system clipboard and :s/a/b/. Pure Zsh, no dependencies.
  image:
    light: /logo.svg
    dark: /logo-dark.svg
    alt: ZVM - zsh-vi-mode
  actions:
    - theme: brand
      text: Get Started
      link: /guide/getting-started
    - theme: alt
      text: Install
      link: '#install'
    - theme: alt
      text: Star on GitHub
      link: https://github.com/jeffreytse/zsh-vi-mode

features:
  - icon: ⚡
    title: Leave insert mode instantly
    details: "Esc switches modes at once, without Zsh's 0.4 s KEYTIMEOUT wait. Keys are handled in under 1 ms."
    link: /reference/configuration#readkey-engine
    linkText: How it works
  - icon: ✏️
    title: Always know your mode
    details: A block, beam or underline cursor for normal, insert and operator-pending mode, in every major terminal and tmux.
    link: /how-to/custom-cursor-style
    linkText: Customize
  - icon: 🪐
    title: "Change <code>\"foo\"</code> to <code>'foo'</code> with <code>cs\"'</code>"
    details: Add, change and delete quotes, brackets, tags and function calls, vim-surround style.
    link: /reference/surround
    linkText: Surround keys
  - icon: 📒
    title: Yank to your real clipboard
    details: Copy and paste with the system clipboard on macOS, Linux and WSL, and over SSH with OSC 52.
    link: /how-to/system-clipboard
    linkText: Set up
  - icon: 💬
    title: "Fix every typo with <code>:%s/teh/the/g</code>"
    details: "A Vim-style command line on <code>:</code>, with <code>:w</code>, <code>:r</code>, <code>:s</code> and line ranges."
    link: /reference/command-line
    linkText: Commands
  - icon: 🧽
    title: "Step <code>0x0f</code> to <code>0x10</code> with <code>ctrl-a</code>"
    details: "ctrl-a and ctrl-x add to numbers as Vim does: decimal, hex, binary, and octal or letters if you like. The switch pack flips true to false, weekdays and months too."
    link: /reference/increment-decrement
    linkText: Details
---

<div class="home-section">

## Why switch from `bindkey -v`?

<div class="why-grid">
<div>

### More of Vim

Zsh's own vi mode has no surrounds, no visual block mode and only word
text objects. ZVM adds text objects for quotes, brackets and tags,
vim-surround, visual block, `ctrl-a`/`ctrl-x` and an Ex command line.

[See the full comparison →](/guide/why-zvm#comparison)

</div>
<div>

### Fast

It loads in about 10 ms and handles each key in under 1 ms. The test
suite measures both and fails when either one gets slower. `Esc` doesn't
wait for `KEYTIMEOUT`.

[Start-up options →](/reference/configuration#initialization-mode)

</div>
<div>

### Works with your setup

It's tested alongside zsh-syntax-highlighting and zsh-autosuggestions,
and keeps the keybindings your `.zshrc` and other plugins define. Its
Vim behavior is checked against Neovim.

[Run your own commands →](/how-to/execute-extra-commands)

</div>
</div>

## Install {#install}

Add it with the plugin manager you already use, then open a new shell.
[Antigen, zplug, Antibody, AUR, Nix and more →](/guide/installation)

::: code-group

```shell [zinit]
zinit ice depth=1
zinit light jeffreytse/zsh-vi-mode
```

```shell [Oh My Zsh]
git clone https://github.com/jeffreytse/zsh-vi-mode \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-vi-mode
# then, in ~/.zshrc, before oh-my-zsh.sh is sourced:
plugins+=(zsh-vi-mode)
```

```shell [Homebrew]
brew install zsh-vi-mode
# then add to ~/.zshrc:
source $(brew --prefix)/opt/zsh-vi-mode/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
```

```shell [Manual]
git clone https://github.com/jeffreytse/zsh-vi-mode.git $HOME/.zsh-vi-mode
echo 'source $HOME/.zsh-vi-mode/zsh-vi-mode.plugin.zsh' >> ~/.zshrc
```

:::

<p class="next-cta">
New to vi mode? <a href="/guide/getting-started">Take the 5-minute tour →</a>
</p>

</div>
