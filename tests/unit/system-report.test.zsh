# zvm_system_report and zvm_version: each test loads the plugin in a new
# zsh, with the configuration it gives.

setup() {
  TMP=$(mktemp -d "${TMPDIR:-/tmp}/zvm-report-test.XXXXXX")
}

teardown() {
  command rm -rf -- $TMP
}

# report <code before loading> [<plugin file>] -- the report in REPLY
report() {
  REPLY=$(cd $TMP && zsh -f -c "
    $1
    source ${(q)${2:-$ZT_PLUGIN}}
    zvm_system_report
  " 2>&1)
  # (without the ZVM_AUTO_COMPILE=false of the test runner)
  REPLY=${${REPLY//ZVM_AUTO_COMPILE=false, /}//, ZVM_AUTO_COMPILE=false/}
  REPLY=${REPLY//Settings changed: ZVM_AUTO_COMPILE=false/Settings changed: none}
}

# line <label> -- the value of a line of the report in REPLY, in line
line() {
  line=${${(M)${(f)REPLY}:#- $1: *}#- $1: }
}

test_every_line() {
  local line labels=(
    'Terminal program' 'Operating system' 'ZSH framework' 'ZSH version'
    'ZVM version' 'Readkey engine' 'Settings changed' 'Config and hooks'
    'Prompt' 'Other plugins' 'Main keymap' 'System clipboard' 'Locale'
    'Loaded from')
  report ''
  local l
  for l in $labels; do
    line "$l"
    assert_ne "$line" '' "$l"
  done
  line 'ZVM version'
  assert_match "$line" 'zsh-vi-mode [0-9]*'
  line 'Loaded from'
  local home=${HOME%/}
  assert_eq "$line" "${${ZT_PLUGIN:A}/#$home/~}"
}

test_running_zsh() {
  local line
  report 'SHELL=/bin/sh'
  line 'ZSH version'
  assert_match "$line" "$ZSH_VERSION \\(*\\), SHELL=/bin/sh"
}

test_nothing_changed() {
  local line
  report ''
  line 'Settings changed'
  assert_eq "$line" none
  line 'Config and hooks'
  assert_eq "$line" none
}

test_main_keymap() {
  local line
  # (once initialized: before, zsh's own choice, from $EDITOR and $VISUAL)
  report 'unset EDITOR VISUAL; ZVM_INIT_MODE=sourcing'
  line 'Main keymap'
  assert_eq "$line" viins
  report 'unset EDITOR VISUAL'
  line 'Main keymap'
  assert_eq "$line" emacs
}

test_settings_and_hooks() {
  local line
  report '
    ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
    zvm_config() { ZVM_VI_HIGHLIGHT_BACKGROUND="#123456 x" }
    zvm_after_init_commands=(true true)
    zvm_before_select_vi_mode_commands=(true)'
  line 'Settings changed'
  assert_eq "$line" "ZVM_VI_INSERT_ESCAPE_BINDKEY=jk, ZVM_VI_HIGHLIGHT_BACKGROUND='#123456 x'"
  line 'Config and hooks'
  assert_eq "$line" 'zvm_config, zvm_after_init_commands (2), zvm_before_select_vi_mode_commands (1)'
}

test_engine() {
  local line
  report 'ZVM_READKEY_ENGINE=zle ZVM_INIT_MODE=sourcing'
  line 'Readkey engine'
  assert_eq "$line" 'zle (KEYTIMEOUT=40, ZVM_KEYTIMEOUT=0.4)'
  report ''
  line 'Readkey engine'
  assert_eq "$line" 'nex (KEYTIMEOUT=40, ZVM_KEYTIMEOUT=0.4, ZVM_ESCAPE_KEYTIMEOUT=0.03), not initialized yet'
}

test_clipboard() {
  local line
  report 'ZVM_SYSTEM_CLIPBOARD_ENABLED=true ZVM_CLIPBOARD_USE_OSC52=true'
  line 'System clipboard'
  assert_eq "$line" 'on, OSC 52'
  report 'ZVM_SYSTEM_CLIPBOARD_ENABLED=true ZVM_CLIPBOARD_COPY_CMD=my-copy ZVM_CLIPBOARD_PASTE_CMD=my-paste'
  line 'System clipboard'
  assert_eq "$line" 'on, copy: my-copy, paste: my-paste'
}

test_version_of_its_own_checkout() {
  (( $+commands[git] )) || { zt_skip "no git"; return }
  local line
  # In another repository: not its commit
  command git -C $TMP init -q &&
    command git -C $TMP -c user.name=t -c user.email=t@t commit -q \
      --allow-empty -m other || return
  report ''
  line 'ZVM version'
  assert_not_contains "$line" "$(command git -C $TMP rev-parse --short HEAD)"
  # Loaded from a checkout of its own: its commit
  command mkdir $TMP/zvm && command cp $ZT_PLUGIN $TMP/zvm/ &&
    command git -C $TMP/zvm init -q && command git -C $TMP/zvm add . &&
    command git -C $TMP/zvm -c user.name=t -c user.email=t@t commit -q \
      -m zvm || return
  report '' $TMP/zvm/${ZT_PLUGIN:t}
  line 'ZVM version'
  assert_contains "$line" "($(command git -C $TMP/zvm rev-parse --short HEAD), "
}
