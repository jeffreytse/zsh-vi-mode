<!-- TIP: Hit 'Preview' for a more readable version of this template -->

<!--
TIP: Please keep a pull request to one topic, and give it a title in the
Conventional Commits style, e.g. "fix: keep the cursor column after dd" or
"feat: add gI". See CONTRIBUTING.md for how to work on the plugin.
-->

## Type of change

<!-- Check all that apply [x] -->

- [ ] 🐞 Bug fix (fixes an issue without changing how anything else works)
- [ ] ✨ New feature (a new key binding, option, widget...)
- [ ] 💥 Breaking change (changes an option, a key binding or the public API:
      `zvm_define_widget`, `zvm_bindkey`, the `zvm_*_commands` hooks, `ZVM_*`)
- [ ] 📝 Documentation
- [ ] 🧪 Tests or CI only

## Related issue

<!-- e.g. "Fixes #123". If there is no issue, explain the problem here. -->

## Description

<!-- What does this change, and why? -->

## Vim behaviour

<!--
For a change to how keys behave: what does Vim (or vim-surround) do with the
same keys and text? zsh-vi-mode follows Vim unless the README says otherwise.
Delete this section if it doesn't apply.
-->

Keys:
Text and cursor before:
Vim's result:

## How it was tested

<!--
Please report the following information as possible as you can (run
`zvm_system_report` to get it):

- Terminal program: (e.g. iTerm 3.0.0, Xfce 4.16, xterm 327, other?)
- Operating system: (e.g. Manjaro Linux 5.4.105-1, macOS Mojave 10.13.1, other?)
- ZSH framework: (e.g. oh-my-zsh, prezto, antigen, antibody, zplug, other?)
- ZSH version: 5.x.x
- Readkey engine: (nex, zle or both)
-->

## Checklist

<!-- Check all that apply [x] -->

- [ ] I have read through [CONTRIBUTING.md](https://github.com/jeffreytse/zsh-vi-mode/blob/master/CONTRIBUTING.md) and agree to follow the [Code of Conduct](https://github.com/jeffreytse/zsh-vi-mode/blob/master/CODE_OF_CONDUCT.md)
- [ ] `make test` passes locally
- [ ] I have added a test that fails without this change
      (a `tests/vim/*.cases` line for Vim behaviour, a `tests/behavior` test otherwise)
- [ ] It works on both readkey engines (nex and zle), or the description says why not
- [ ] It keeps working on Zsh 5.3 (the oldest version supported)
- [ ] I have updated the README for a new or changed option or key binding

## Screenshots

<!-- Optional: for cursor, highlighting or other visual changes. -->
