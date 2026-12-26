# The command line of `:` (Ex commands): :w, :r, :s, ranges, :{N}, :q,
# widgets by name, and the editing of the command line itself.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start
}

teardown_file() {
  zs_stop
}

setup() {
  command rm -f -- $ZS_DIR/out $ZS_DIR/in
}

# ex <keys after :>  -- type a command line (from normal mode) and run it
ex() {
  zs_mark
  zs_keys ":$1<CR>"
}

test_bare_write_saves_the_line_to_the_history() {
  zs_reset $'echo one\necho two' 0 n
  ex 'w'
  assert_eq "$zs_buffer" '' "the line is cleared"
  assert_contains "$ZS_OUT" 'Saved to the history'
  zs_keys 'k'
  assert_eq "$zs_buffer" $'echo one\necho two' "Up brings it back"
  zs_keys 'j'
  assert_eq "$zs_buffer" '' "and Down the empty line"
}

test_write_to_a_file() {
  zs_reset $'echo one\necho two' 3 n
  ex 'w $ZT_DIR/out'
  assert_eq "$zs_buffer" $'echo one\necho two' "the line is kept"
  assert_eq "$(<$ZS_DIR/out)" $'echo one\necho two'
  assert_contains "$ZS_OUT" '2L written'
  # (an existing file only with !)
  zs_reset 'echo three' 0 n
  ex 'w $ZT_DIR/out'
  assert_contains "$ZS_OUT" 'E13: File exists'
  assert_eq "$(<$ZS_DIR/out)" $'echo one\necho two'
  ex 'w! $ZT_DIR/out'
  assert_eq "$(<$ZS_DIR/out)" 'echo three'
  ex 'w >> $ZT_DIR/out'
  assert_eq "$(<$ZS_DIR/out)" $'echo three\necho three'
}

test_write_a_range() {
  zs_reset $'a\nb\nc\nd' 0 n
  ex '2,3w $ZT_DIR/out'
  assert_eq "$(<$ZS_DIR/out)" $'b\nc'
}

test_write_to_a_command() {
  zs_reset 'echo piped' 0 n
  ex 'w !cat > $ZT_DIR/out'
  assert_eq "$(<$ZS_DIR/out)" 'echo piped'
  assert_eq "$zs_buffer" 'echo piped'
}

test_write_and_quit() {
  zs_reset 'echo x' 0 n
  ex 'wq $ZT_DIR/out'
  assert_eq "$(<$ZS_DIR/out)" 'echo x'
  assert_eq "$zs_buffer" '' "the line is abandoned"
}

test_read_a_file() {
  print -r -- $'one\ntwo' > $ZS_DIR/in
  zs_reset $'a\nb' 0 n
  ex 'r $ZT_DIR/in'
  assert_eq "$zs_buffer" $'a\none\ntwo\nb' "below the current line"
  assert_eq "$zs_cursor" 2 "on the first line read"
  ex '0r $ZT_DIR/in'
  assert_eq "$zs_buffer" $'one\ntwo\na\none\ntwo\nb' "0: above the first line"
  ex 'r $ZT_DIR/nothing'
  assert_contains "$ZS_OUT" "E484: Can't open file"
}

test_read_into_an_empty_line() {
  zs_reset '' 0 n
  ex 'r !echo one; echo two'
  assert_eq "$zs_buffer" $'one\ntwo'
}

test_read_a_command() {
  zs_reset 'a' 0 n
  ex 'r !echo hi'
  assert_eq "$zs_buffer" $'a\nhi'
}

test_substitute() {
  zs_reset $'foo foo\nfoo' 0 n
  ex 's/foo/bar/'
  assert_eq "$zs_buffer" $'bar foo\nfoo' "the first match of the line"
  ex '%s/foo/baz/g'
  assert_eq "$zs_buffer" $'bar baz\nbaz' "g: every match, %: every line"
  assert_eq "$zs_cursor" 8 "on the last line changed"
  zs_keys 'u'
  assert_eq "$zs_buffer" $'bar foo\nfoo' "undone at once"
}

test_substitute_groups_and_match() {
  zs_reset 'foo bar' 0 n
  ex 's/(f)(o+)/\2\1/'
  assert_eq "$zs_buffer" 'oof bar'
  ex 's/bar/[&]/'
  assert_eq "$zs_buffer" 'oof [bar]'
  ex 's#\[#<lt>#'
  assert_eq "$zs_buffer" 'oof <bar]'
  ex 's/ /\r/'
  assert_eq "$zs_buffer" $'oof\n<bar]' "\\r: a new line"
}

test_substitute_flags_and_errors() {
  zs_reset 'Foo foo' 0 n
  ex 's/foo/x/gi'
  assert_eq "$zs_buffer" 'x x' "i: ignoring case"
  ex 's/nothing/y/'
  assert_contains "$ZS_OUT" 'E486: Pattern not found: nothing'
  ex 's/(/y/'
  assert_contains "$ZS_OUT" 'E383: Invalid search string'
  ex 's/x/y/q'
  assert_contains "$ZS_OUT" 'E488: Trailing characters'
  assert_eq "$zs_buffer" 'x x'
}

test_substitute_empty_matches() {
  zs_reset 'abc' 0 n
  ex 's/x*/-/g'
  assert_eq "$zs_buffer" '-a-b-c' "(as Vim: none after the last character)"
  zs_reset 'aaa' 0 n
  ex 's/^a/b/g'
  assert_eq "$zs_buffer" 'baa' "^ only at the start of the line"
}

test_ranges() {
  zs_reset $'a\na\na\na' 0 n
  ex '2,3s/a/b/'
  assert_eq "$zs_buffer" $'a\nb\nb\na'
  ex '.,$s/^/-/'
  assert_eq "$zs_buffer" $'a\nb\n-b\n-a' "from the current line (the last changed)"
  ex '1;2s/a/c/'
  assert_contains "$ZS_OUT" 'E492'
  zs_reset $'a\na\na\na' 0 n
  ex '3,2s/a/d/'
  assert_eq "$zs_buffer" $'a\nd\nd\na' "a backward range is swapped"
  ex '2,9s/a/e/'
  assert_contains "$ZS_OUT" 'E16: Invalid range'
  ex '.+1s/a/f/'
  assert_eq "$zs_buffer" $'a\nd\nd\nf' "an offset from the current line"
}

test_count_gives_a_range() {
  zs_reset $'a\na\na' 0 n
  zs_keys '2:s/a/b/<CR>'
  assert_eq "$zs_buffer" $'b\nb\na'
}

test_visual_selection_gives_a_range() {
  zs_reset $'a\na\na' 2 n
  zs_keys 'vj:s/a/b/<CR>'
  assert_eq "$zs_buffer" $'a\nb\nb'
  assert_eq "$zs_mode" n
  # ('< and '> are those of the last selection afterwards)
  ex "'<s/b/c/"
  assert_eq "$zs_buffer" $'a\nc\nb'
}

test_marks_without_a_selection() {
  zs_stop
  zs_start || return
  zs_reset 'a' 0 n
  ex "'<,'>s/a/b/"
  assert_contains "$ZS_OUT" 'E20: Mark not set'
}

test_go_to_a_line() {
  zs_reset $'a\n  b\nc' 0 n
  ex '2'
  assert_eq "$zs_cursor" 4 "on the first non-blank character"
  ex '$'
  assert_eq "$zs_cursor" 6
  ex '1'
  assert_eq "$zs_cursor" 0
  ex '99'
  assert_eq "$zs_cursor" 6 "past the last line: the last line"
}

test_quit_abandons_the_line() {
  zs_reset 'echo x' 0 n
  ex 'q'
  assert_eq "$zs_buffer" ''
}

test_widget_by_name() {
  zs_reset 'echo x' 0 n
  ex 'kill-whole-line'
  assert_eq "$zs_buffer" '' "as execute-named-cmd did"
  ex 'nosuchthing'
  assert_contains "$ZS_OUT" 'E492: Not an editor command: nosuchthing'
}

test_cancel() {
  zs_reset 'aaa' 0 n
  zs_keys ':s/a/b/<Esc>'
  assert_eq "$zs_buffer" 'aaa'
  assert_eq "$zs_mode" n
  zs_keys ':<BS>'
  assert_eq "$zs_buffer" 'aaa'
  zs_keys 'x'
  assert_eq "$zs_buffer" 'aa' "back in normal mode after Backspace on :"
}

test_shown_while_typing() {
  zs_reset 'aaa' 0 n
  zs_mark
  zs_type ':s/a'
  zs_wait_output ':s/a_' 2
  zs_type '/b/<CR>'
  zs_dump
  assert_eq "$zs_buffer" 'baa'
}

test_message_below_a_two_line_prompt() {
  zs_stop
  zs_start "PS1=\$'info\\n> '" || return
  zs_reset 'echo x' 0 n
  zs_mark
  zs_keys ':w<CR>'
  # (once, zle wrote it over the line, and then cleared the line above)
  assert_contains "$ZS_OUT" 'Saved to the history'
  assert_not_contains "$ZS_OUT" $'\e[ASaved to the history'
  zs_stop
  setup_file
}

test_editing_the_command_line() {
  zs_reset 'aaa' 0 n
  zs_keys ':s/x/y/<C-u>s/a/b/<CR>'
  assert_eq "$zs_buffer" 'baa' "Ctrl-U clears the line"
  zs_keys ':s/a/c/ foo<C-w><BS><CR>'
  assert_eq "$zs_buffer" 'bca' "Ctrl-W deletes the word before"
}

test_insert_the_word_under_the_cursor_or_a_register() {
  # Ctrl-R as in Vim: replace every darkman on the line without typing it
  # (#231)
  local line='ln -sf ../syncthing/dotfiles/darkman .config/darkman'
  zs_reset "$line" 30 n
  ex 's/<C-r><C-w>/direnv/g'
  assert_eq "$zs_buffer" 'ln -sf ../syncthing/dotfiles/direnv .config/direnv' \
    "Ctrl-R Ctrl-W: the word under the cursor"
  zs_reset 'one two' 3 n
  ex 's/<C-r><C-w>/X/'
  assert_eq "$zs_buffer" 'one X' "or the one after it"
  zs_reset 'a ../x/y b' 3 n
  ex 's#<C-r><C-a>#Z#'
  assert_eq "$zs_buffer" 'a Z b' "Ctrl-R Ctrl-A: the WORD"
  zs_reset "$line" 30 n
  zs_keys 'yiw'
  ex 's/<C-r>"/direnv/g'
  assert_eq "$zs_buffer" 'ln -sf ../syncthing/dotfiles/direnv .config/direnv' \
    'Ctrl-R ": the unnamed register'
  zs_reset 'foo bar' 0 n
  zs_keys '"qyiw'
  ex 's/bar/<C-r>q/'
  assert_eq "$zs_buffer" 'foo foo' "Ctrl-R q: a named register"
  zs_reset 'foo bar' 0 n
  zs_keys 'yy'
  ex 's/bar/<C-r>"/'
  assert_eq "$zs_buffer" 'foo foo bar' "a line, without its newline"
}

test_ctrl_r_ctrl_w_takes_the_custom_word_characters() {
  # With ZVM_VI_WORD_CHARS (#196), the word is made of those characters
  zs_eval "ZVM_VI_WORD_CHARS='[:alnum:]'"
  zs_reset 'echo FOO_BAR FOO' 6 n
  ex 's/<C-r><C-w>/X/'
  zs_eval "ZVM_VI_WORD_CHARS='[:alnum:]_'"
  assert_eq "$zs_buffer" 'echo X_BAR FOO' "the word stops at _"
}

test_command_line_history() {
  zs_reset 'aaaa' 0 n
  ex 's/a/b/'
  ex '2'
  zs_keys ':<Up><Up><CR>'
  assert_eq "$zs_buffer" 'bbaa' "Up goes back through the command lines"
  zs_keys ':s<Up><CR>'
  assert_eq "$zs_buffer" 'bbba' "the ones starting with what was typed"
  zs_keys ':<Up><Up><Down><CR>'
  assert_eq "$zs_buffer" 'bbbb' "Down goes forward again"
}

test_command_line_history_with_a_star() {
  # (what was typed, a * in it, taken as it is)
  zs_reset 'aaa' 0 n
  ex 's/a*/X/'
  ex 's/X/Y/'
  zs_reset 'aaa' 0 n
  zs_keys ':s/a*<Up><CR>'
  assert_eq "$zs_buffer" 'X' 'the one starting with s/a*'
}

# User commands (zvm_define_command), defined in the session
define_user_commands() {
  zs_eval 'upper_cmd() {
    local -a l=("${(@ps:\n:)BUFFER}"); local -i i
    for (( i = ZVM_EX_LINE1; i <= ZVM_EX_LINE2; i++ )); do l[i]=${(U)l[i]}; done
    BUFFER=${(pj:\n:)l}
  }
  show_cmd() {
    zle -M "n=$# a2=$2 b=$ZVM_EX_BANG r=$ZVM_EX_LINE1,$ZVM_EX_LINE2/$ZVM_EX_RANGED raw=$ZVM_EX_ARGS"
  }
  fail_cmd() { zle -M "it failed"; return 3 }
  zvm_define_command Upper upper_cmd
  zvm_define_command Show2 show_cmd
  zvm_define_command Fail fail_cmd'
}

test_user_command_gets_the_range() {
  define_user_commands
  zs_reset $'a\nb\nc' 0 n
  ex 'Upper'
  assert_eq "$zs_buffer" $'A\nb\nc' "the current line without a range"
  ex '2,3Upper'
  assert_eq "$zs_buffer" $'A\nB\nC' "a range"
  zs_reset $'a\nb\nc' 0 n
  ex '%Upper'
  assert_eq "$zs_buffer" $'A\nB\nC' "% is every line"
}

test_user_command_from_visual_mode() {
  define_user_commands
  zs_reset $'a\nb\nc' 2 n
  zs_keys 'vj:Upper<CR>'
  assert_eq "$zs_buffer" $'a\nB\nC' "the lines of the selection"
  assert_eq "$zs_mode" n
}

test_user_command_gets_arguments_and_bang() {
  define_user_commands
  zs_reset 'abc' 0 n
  ex 'Show2! one "two words"'
  assert_contains "$ZS_OUT" 'n=2 a2=two words b=true r=1,1/0 raw=one "two words"'
  ex 'Show2'
  assert_contains "$ZS_OUT" 'n=0 a2= b=false r=1,1/0 raw='
}

test_user_command_errors() {
  define_user_commands
  zs_reset 'abc' 0 n
  ex 'Fail'
  assert_contains "$ZS_OUT" 'it failed' "its own message"
  assert_eq "$zs_buffer" 'abc'
  ex 'Nope'
  assert_contains "$ZS_OUT" 'E492: Not an editor command: Nope'
  zs_eval 'zvm_define_command Ghost no_such_function'
  ex 'Ghost'
  assert_contains "$ZS_OUT" 'E117: Unknown function: no_such_function'
}

test_user_command_names_start_with_an_uppercase_letter() {
  zs_eval 'f() { BUFFER=x }
    { zvm_define_command s f; print $?; zvm_define_command 2x f; print $?
      zvm_define_command Ok; print $? } > $ZT_DIR/out 2>/dev/null'
  assert_eq "$(<$ZS_DIR/out)" $'1\n1\n1' "lowercase, digit first or no function: refused"
  zs_reset 'aaa' 0 n
  ex 's/a/b/'
  assert_eq "$zs_buffer" 'baa' ":s is still the built-in one"
}

test_user_command_redefined() {
  define_user_commands
  zs_eval 'lower_cmd() { BUFFER=${(L)BUFFER} }; zvm_define_command Upper lower_cmd'
  zs_reset 'ABC' 0 n
  ex 'Upper'
  assert_eq "$zs_buffer" 'abc' "the last definition runs"
  zs_eval 'zvm_define_command Upper upper_cmd'
}

test_command_lists_the_user_commands() {
  define_user_commands
  zs_reset 'abc' 0 n
  ex 'command'
  assert_contains "$ZS_OUT" 'Upper  upper_cmd'
  assert_contains "$ZS_OUT" 'Fail  fail_cmd'
  ex 'command Up'
  assert_contains "$ZS_OUT" 'Upper  upper_cmd'
  assert_not_contains "$ZS_OUT" 'Fail  fail_cmd' "only the names starting with the argument"
}

# :cd as Vim's (home, -, a directory, ~ and parameters), the line kept,
# the prompt's hooks run; :pwd
test_cd_and_pwd() {
  # (PWD has no // as ZS_DIR may, from TMPDIR)
  local d=${ZS_DIR//\/\//\/}
  mkdir -p $ZS_DIR/cd1/sub $ZS_DIR/cd2
  zs_eval 'cd_pre() { print -r -- "pre $PWD" >> $ZT_DIR/pre }; precmd_functions+=(cd_pre)
here() { print -r -- $PWD > $ZT_DIR/out }'
  : > $ZS_DIR/pre
  zs_reset 'echo hi' 2 n
  ex 'cd $ZT_DIR/cd1'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d/cd1" ":cd {dir}"
  assert_eq "$zs_buffer" 'echo hi' "the line kept"
  assert_contains "$(<$ZS_DIR/pre)" "pre $d/cd1" "the prompt's hooks run"
  ex 'cd sub'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d/cd1/sub" "a relative one"
  ex 'cd -'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d/cd1" ":cd -"
  ex 'cd ~/cd2'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d/cd2" "~ (HOME is the session's dir)"
  ex 'cd'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d" ":cd: home"
  ex 'cd nowhere'
  assert_contains "$ZS_OUT" 'E344: Can'"'"'t find directory "nowhere"'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d" "where it was"
  ex 'cd a b'
  assert_contains "$ZS_OUT" 'E172: Only one directory name allowed'
  ex 'cd cd1'
  ex 'pwd'
  assert_contains "$ZS_OUT" 'cd1' "the directory shown"
  zs_eval 'precmd_functions=(${precmd_functions:#cd_pre}); builtin cd'
}

# ZVM_CD_FUNC (an extension's) chooses the directory of :cd first
test_cd_func() {
  local d=${ZS_DIR//\/\//\/}
  mkdir -p $ZS_DIR/cdf
  zs_eval 'here() { print -r -- $PWD > $ZT_DIR/out }
pick_dir() {
  case $1 in
    x) REPLY=$ZT_DIR/cdf;;
    bad) REPLY="no such: $1"; return 1;;
    *) return 2;;
  esac
}
ZVM_CD_FUNC=pick_dir; builtin cd'
  zs_reset '' 0 n
  ex 'cd x'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d/cdf" "chosen by it"
  ex 'cd bad'
  assert_contains "$ZS_OUT" 'no such: bad' "its reason"
  ex 'cd'
  zs_eval here
  assert_eq "$(<$ZS_DIR/out)" "$d" "left to :cd"
  zs_eval 'ZVM_CD_FUNC='
}

# :registers and :display, as Vim's: type, name and text of each register
# that has some (lines end in ^J), or of those named
test_registers() {
  zs_reset 'echo hello world' 5 n
  zs_keys '"ayiw'
  zs_keys '"byy'
  zs_keys 'w"-yiw'
  ex 'registers'
  assert_contains "$ZS_OUT" 'Type Name Content'
  assert_contains "$ZS_OUT" '  c  "a   hello'
  assert_contains "$ZS_OUT" '  l  "b   echo hello world^J' "a line ends in ^J"
  assert_contains "$ZS_OUT" '  c  "-   world'
  assert_contains "$ZS_OUT" '  c  ""   world' "the unnamed one: the last"
  assert_not_contains "$ZS_OUT" '"c ' "not one without text"
  ex 'reg a-'
  assert_contains "$ZS_OUT" '"a   hello'
  assert_contains "$ZS_OUT" '"-   world'
  assert_not_contains "$ZS_OUT" '"b ' "only those named"
  ex 'di B'
  assert_contains "$ZS_OUT" '"b   echo hello world^J' ":display, A-Z as a-z"
  assert_not_contains "$ZS_OUT" '"a ' "only b"
}
