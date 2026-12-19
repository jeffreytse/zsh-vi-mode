---
title: "Testing Your Extension"
description: "Test a zsh-vi-mode extension in real zsh sessions with zsh-vi-mode's own test harness: type keys, check the line, run it in CI."
---

# Testing Your Extension

Test your extension the way zsh-vi-mode tests itself: in a real
interactive zsh, through a pseudo-terminal. Your test types keys in Vim
notation (`ciw`, `<Esc>`, `<C-a>`) and checks the line, the cursor, the
mode and the highlights afterwards. Every test runs on both of
zsh-vi-mode's key engines. You need zsh only.

Your tests use the test harness of a zsh-vi-mode checkout, so you don't
copy anything into your extension's repository.

## A first test

Put your tests in a `tests` directory next to your extension:

```
my-ext/
├── my-ext.plugin.zsh
└── tests/
    └── my-ext.test.zsh
```

This one tests the [sudo example](/guide/example-extensions#sudo):

```zsh
# tests/sudo.test.zsh
source $ZT_ROOT/tests/lib/session.zsh

# (the extension: next to this tests directory)
EXT_DIR=${${(%):-%x}:A:h:h}

# One zsh session for the whole file, with the extension loaded
setup_file() { zs_start "source ${(q)EXT_DIR}/sudo.plugin.zsh"; }
teardown_file() { zs_stop; }

test_gS_toggles_sudo() {
  zs_reset 'apt update' 4 n      # this line, the cursor at 4, normal mode
  zs_keys 'gS'
  assert_eq "$zs_buffer" 'sudo apt update'
  assert_eq "$zs_cursor" 9 "the cursor stays on its character"
  zs_keys '.'
  assert_eq "$zs_buffer" 'apt update' ". takes it away"
}
```

Run it with the runner of a zsh-vi-mode checkout:

```sh
git clone --depth 1 https://github.com/jeffreytse/zsh-vi-mode ~/src/zsh-vi-mode
zsh ~/src/zsh-vi-mode/tests/run.zsh tests
```

```
✓ tests/sudo.test.zsh (1 passed, 0s)
✓ tests/sudo.test.zsh (1 passed, 1s)

2 passed, 0 failed, 0 skipped, 0 known bugs in 1.1s
```

(Once for each key engine, NEX and ZLE.)

A failure says what was expected, what was there, and the state of the
line editor at the time:

```
  FAIL gS_toggles_sudo
      values differ
        expected: sudo apt upgrade
        actual:   sudo apt update
        session: buffer='sudo apt update' cursor=9 mode=n keymap=vicmd ...
```

## What a test can do

A test file defines functions named `test_*`, run in order.
`setup_file`/`teardown_file` run once around them, and `setup`/`teardown`
around each one.

| Function | What it does |
| --- | --- |
| `zs_start [line...]` | Starts a session. The lines run before zsh-vi-mode is sourced: load your extension and set its options there. |
| `zs_reset <buffer> [cursor] [mode]` | Begins a fresh line with this text, cursor and mode (`n` or `i`). |
| `zs_keys <keys>` | Types keys in Vim notation (`"agriw`, `cia"x"<Esc>`, `<C-v>`, `<CR>`), then reads the state. |
| `zs_eval <code>` | Runs code inside a widget, then reads the state. For example, setting a register: `zs_eval 'zvm_register_set a "X"'`. |
| `zs_run <command>` | Runs a command line. Its output is in `ZS_OUT`. |
| `zs_mark` | Forgets the terminal output so far, before checking `ZS_OUT` for a message (`zle -M`). |
| `zs_sleep <seconds>` | Waits, for a background job (`zvm_async`) to finish. |
| `zs_stop` | Ends the session. |

After `zs_keys`, `zs_eval` and `zs_reset`, these hold the state:
`zs_buffer`, `zs_cursor`, `zs_mode` (`n`, `i`, `v`, `vl`, `vb`, `r`),
`zs_keymap`, `zs_mark`, `zs_cutbuffer`, `zs_region_highlight` (an array)
and `zs_last_widget`. For any other variable, list it in `ZS_DUMP_VARS`
before `zs_start`. Its value is then in `zs_v[name]` after each read:

```zsh
setup_file() {
  ZS_DUMP_VARS=(MY_EXT_STATE)
  zs_start "source ${(q)EXT_DIR}/my-ext.plugin.zsh"
}
test_state() {
  zs_reset 'abc' 0 n
  zs_keys 'gX'
  assert_eq "${zs_v[MY_EXT_STATE]}" 'on'
}
```

Assertions record a failure and keep going, so one test can report
several problems:

| Assertion | Passes when |
| --- | --- |
| `assert_eq <actual> <expected> [message]` | they are equal |
| `assert_ne <actual> <other> [message]` | they differ |
| `assert_contains <text> <part> [message]` | the text contains the part |
| `assert_not_contains <text> <part> [message]` | it doesn't |
| `assert_match <text> <zsh pattern> [message]` | the pattern matches (escape `(` and `)` as `\\(`) |
| `assert_true <command...>` / `assert_false <command...>` | the command succeeds / fails |

`skip "reason"` skips a test.

## Running them

```sh
zsh ~/src/zsh-vi-mode/tests/run.zsh tests                 # all, both engines
zsh ~/src/zsh-vi-mode/tests/run.zsh -e nex tests          # one engine
zsh ~/src/zsh-vi-mode/tests/run.zsh -k toggle tests       # tests named *toggle*
zsh ~/src/zsh-vi-mode/tests/run.zsh -v tests              # list the passing ones too
```

To test against another copy of zsh-vi-mode (one you are changing, say),
set `ZT_PLUGIN` to its `zsh-vi-mode.zsh`.

## In GitHub Actions

Test against the zsh-vi-mode release your extension needs (the version in
its `ZVM_EXTENSIONS` entry), and against `master` to hear early about
changes:

```yaml
# .github/workflows/test.yml
name: test
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        zvm: [master]   # and release tags, e.g. v0.14.0
    steps:
      - uses: actions/checkout@v4
      - uses: actions/checkout@v4
        with:
          repository: jeffreytse/zsh-vi-mode
          ref: ${{ matrix.zvm }}
          path: .zsh-vi-mode
      - run: sudo apt-get update && sudo apt-get install -y zsh
      - run: zsh .zsh-vi-mode/tests/run.zsh tests
```

The harness belongs to zsh-vi-mode's own tests. It may change between
releases, and its changes are listed in the release notes. Testing against
a release tag keeps your CI steady.
