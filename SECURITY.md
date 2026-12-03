# Security Policy

## Supported versions

Security fixes go into the `master` branch and the next release. Please
make sure a problem still happens with the latest release (or `master`)
before reporting it.

| Version | Supported |
| ------- | --------- |
| latest release (currently 0.12.x) and `master` | ✅ |
| older releases | ❌ |

## Reporting a vulnerability

**Please don't report security problems in public issues, pull requests or
discussions.**

Email <jeffreytse.mail@gmail.com> with the subject line
`[zsh-vi-mode security]`, and include:

- what the problem is and what an attacker could do with it
- how to reproduce it: the keys typed, the command line, your zsh-vi-mode
  settings and other plugins (`zvm_system_report` prints most of this)
- the versions affected, if you know
- a fix or workaround, if you have one

You should get an answer within a week. We'll keep you updated while we
work on a fix, agree with you on when to make it public, and credit you in
the release notes unless you'd rather not be named.

## Scope

zsh-vi-mode runs inside your interactive shell, so problems like these are
in scope:

- text on the command line, in the clipboard or in a pasted string being
  run as code (for example through `eval`) instead of being edited
- `gx` (`ZVM_OPEN_*_CMD`) or `vv` (`ZVM_VI_EDITOR`, temporary files in
  `ZVM_TMPDIR`) doing more than opening the URL, path or editor
- the clipboard integration (`pbcopy`, `xclip`, `wl-copy`, OSC 52...)
  leaking or running data it shouldn't
- terminal escape sequences written by zsh-vi-mode being abused by text
  it displays

Out of scope: problems that need someone to already control your zshrc,
your environment variables or the commands on your `PATH`, and problems
in zsh, your terminal or other plugins themselves (please report those to
their projects).
