---
name: 🐞 Bug
about: File a bug/issue
title: "[BUG] <title>"
labels: Bug, Needs Triage
assignees: ""
---

<!-- ISSUES NOT FOLLOWING THIS TEMPLATE WILL BE CLOSED AND DELETED -->

<!--
TIP: Please search to see if an issue already exists for the bug you encountered.
-->

<!--
TIP: Please report security problems privately as described in SECURITY.md
(https://github.com/jeffreytse/zsh-vi-mode/blob/master/SECURITY.md), not here.
-->

<!-- TIP: Hit 'Preview' for a more readable version of this template -->

## General information

<!-- TIP: You can open a new terminal program, and then run the following
command `zvm_system_report | pbcopy` to copy straight to clipboard, then
paste here -->

<!--
Please report the following information as possible as you can:

- Terminal program: (e.g. iTerm 3.0.0, Xfce 4.16, xterm 327, tmux 3.4, other?)
- Operating system: (e.g. Manjaro Linux 5.4.105-1, macOS Mojave 10.13.1, other?)
- ZSH framework: (e.g. oh-my-zsh, prezto, antigen, antibody, zplug, zinit, other?)
- ZSH version: 5.x.x (zsh-vi-mode needs 5.3 or newer)
- ZVM version: 0.x.x
-->

## Configuration

<!--
- Readkey engine: (nex is the default, or zle if you set ZVM_READKEY_ENGINE)
- Your zsh-vi-mode settings: (any ZVM_* options, zvm_config, zvm_bindkey or
  zvm_*_commands from your zshrc)
- Other zsh plugins loaded: (e.g. zsh-syntax-highlighting,
  zsh-autosuggestions, fzf, powerlevel10k...)
-->

## Basic examination

<!-- Check all that apply [x] -->

- [ ] I have read through the [README](https://github.com/jeffreytse/zsh-vi-mode) page
- [ ] I have the latest version of zsh-vi-mode
- [ ] I have tested with another terminal program <!-- e.g. Xfce4, iTerm, etc. -->
- [ ] I can reproduce it with a minimal configuration (no other plugins):
      `zsh -df`, then `source /path/to/zsh-vi-mode.plugin.zsh`
      <!-- if not, say which plugin or setting is needed to reproduce it -->

## Problem description

<!-- This is a summary description on the problem -->

## Reproduction steps

<!--
Please be exact about the keys typed, where the cursor was and the text on
the command line, e.g.

1. Type `echo "hello world"` and press <Esc>
2. Move the cursor onto `w` with `b`
3. Type `ci"`
-->

1.
2.
3.

## Expected behavior

<!--
What should happen? For key behaviour, what does Vim (or vim-surround) do
with the same keys and text? zsh-vi-mode follows Vim unless the README says
otherwise.
-->

## Actual behavior

<!-- What happens instead? Include any error message printed. -->

## Screenshots

<!-- Optional: a screenshot or recording for cursor, highlighting or other
visual problems. -->
