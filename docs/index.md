---
layout: home
title: Zsh Vi Mode
titleTemplate: A better vi(vim) mode for Zsh
description: zsh-vi-mode is a pure-Zsh plugin that gives your command line a near-native vi(vim) mode, with surrounds, text objects, a system clipboard and more.

hero:
  name: Zsh Vi Mode
  text: A better vi(vim) mode for Zsh
  tagline: Pure Zsh, no dependencies. Edit your command line the way you edit in Vim.
  image:
    light: /logo.svg
    dark: /logo-dark.svg
    alt: ZVM - zsh-vi-mode
  actions:
    - theme: brand
      text: Get Started
      link: /guide/getting-started
    - theme: alt
      text: Installation
      link: /guide/installation
    - theme: alt
      text: View on GitHub
      link: https://github.com/jeffreytse/zsh-vi-mode

features:
  - icon: ⌛
    title: Fast and near-native
    details: Low key latency and quick mode switching, with behavior checked against Neovim in the test suite.
  - icon: ✏️
    title: Mode-aware cursor
    details: Block, beam and underline cursors show which mode you are in, in every major terminal and tmux.
    link: /how-to/custom-cursor-style
    linkText: Customize
  - icon: 🪐
    title: Surround
    details: Add, change and delete quotes, brackets, tags and function calls, vim-surround style.
    link: /reference/surround
    linkText: Keys
  - icon: 📒
    title: System clipboard
    details: Yank and paste with the system clipboard, on macOS, Linux, WSL, and over SSH with OSC 52.
    link: /how-to/system-clipboard
    linkText: Set up
  - icon: 💬
    title: Ex command line
    details: Press ':' for :w, :r, :s/a/b/g and ranges, as in Vim.
    link: /reference/command-line
    linkText: Commands
  - icon: 🧽
    title: Switch keywords
    details: ctrl-a and ctrl-x step numbers, booleans, operators, weekdays and months.
    link: /reference/increment-decrement
    linkText: Details
---

<div style="max-width: 960px; margin: 64px auto 0;">
  <img class="zvm-demo" src="/media/zsh-vi-mode.gif" alt="Demo: editing a Zsh command line with zsh-vi-mode" width="1200" height="720" loading="lazy">
</div>
