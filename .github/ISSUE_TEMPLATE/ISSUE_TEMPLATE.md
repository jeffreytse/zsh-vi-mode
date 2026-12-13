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

<!-- TIP: Run `zvm_system_report` in the terminal where the problem happens
and paste its output here: it fills in this section and most of the next one.
To copy it straight to the clipboard: `zvm_system_report | pbcopy` (macOS),
`| wl-copy` (Wayland), `| xclip -selection clipboard` (X11) or `| clip.exe`
(WSL) -->

<!--
Please report the following information as possible as you can:

- Terminal program: (e.g. iTerm 3.0.0, Xfce 4.16, xterm 327, tmux 3.4, other?)
- Operating system: (e.g. Manjaro Linux 5.4.105-1, macOS Mojave 10.13.1, other?)
- ZSH framework: (e.g. oh-my-zsh, prezto, antigen, antibody, zplug, zinit, other?)
- ZSH version: 5.x.x (zsh-vi-mode needs 5.3 or newer)
- ZVM version: 0.x.x
-->

<!-- TIP: If you use extensions, start a shell with them off first
(`ZVM_DISABLED_EXTENSIONS=(all)` in your zshrc). If that fixes it, turn
them back on half at a time to find the one at fault, and report it to
that extension's author. `zvm_whence <keymap> <keys>` shows which
extension or file defined a key. -->

## Configuration

<!--
The second part of zvm_system_report's output goes here (readkey engine,
settings changed, hooks, other plugins...). Please also add:

- Your zsh-vi-mode configuration from your zshrc: zvm_config, zvm_bindkey,
  zvm_define_widget and the zvm_*_commands you use
- Other zsh plugins it doesn't list (e.g. ones that bind keys or wrap zle
  widgets)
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
