# The packs (packs/), turned on with ZVM_PACKS: argument (the ia and aa
# text objects), calc (= lines, "= and g= work out arithmetic), case
# (crs, crc, crk, cru convert names), exchange (cx{motion} swaps two
# texts), jump (directories: tested in jump.test.zsh), split (gS splits
# a command into lines and joins it back), replace (gr{motion} replaces text with a register) and switch
# (Ctrl-A and Ctrl-X cycle words such as GET and POST); and how they are
# loaded

source $ZT_ROOT/tests/lib/session.zsh

PACKS=(argument calc case exchange jump label replace sort split subword switch)

setup_file() {
  ZS_DUMP_VARS=(out)
  zs_start "ZVM_PACKS=($PACKS)"
}
teardown_file() { zs_stop; }

test_they_load() {
  zs_run 'print -r -- "status=${(j:,:)${(@kv)ZVM_EXTENSION_STATUS}}"'
  local name
  for name in $PACKS; do
    assert_match "$ZS_OUT" "*status=*$name,ok*" "$name loads"
  done
}

# --- loading -------------------------------------------------------------

test_a_pack_added_later_loads_at_the_next_prompt() {
  ZS_DUMP_VARS=(out)
  zs_start || return
  zs_eval 'out=${+functions[zvm_calc_operator]}'
  assert_eq "${zs_v[out]}" 0 "no pack by default"
  zs_run 'ZVM_PACKS+=(calc)'
  zs_reset 'x 1+1' 2 n
  zs_keys 'g=iW'
  assert_eq "$zs_buffer" 'x 2' "loaded at the next prompt"
  zs_eval 'out=${ZVM_EXTENSION_SOURCES[calc]}'
  assert_eq "${zs_v[out]}" "${ZT_ROOT:A}/packs/calc/calc.plugin.zsh"
}

test_a_name_that_is_no_pack() {
  ZS_DUMP_VARS=(out)
  zs_start 'ZVM_PACKS=(nope calc)' || return
  assert_contains "$ZS_OUT" "no pack 'nope' (the packs are argument, calc," \
    "reported, with the packs there are"
  zs_eval 'out=${ZVM_EXTENSION_STATUS[nope]},${ZVM_EXTENSION_STATUS[calc]}'
  assert_eq "${zs_v[out]}" 'failed (no such pack),ok' "the others still load"
  zs_mark
  zs_run 'true'
  assert_not_contains "$ZS_OUT" "no pack" "reported once"
}

test_a_disabled_pack() {
  ZS_DUMP_VARS=(out)
  zs_start 'ZVM_PACKS=(calc)' 'ZVM_DISABLED_EXTENSIONS=(calc)' || return
  zs_eval 'out=${ZVM_EXTENSION_STATUS[calc]}'
  assert_eq "${zs_v[out]}" disabled
}

test_installed_without_its_packs() {
  local dir=$(mktemp -d "${TMPDIR:-/tmp}/zvm-packs.XXXXXX")
  cp $ZT_PLUGIN $dir/zsh-vi-mode.zsh
  ZT_PLUGIN=$dir/zsh-vi-mode.zsh zs_start 'ZVM_PACKS=(calc)'
  assert_contains "$ZS_OUT" \
    "no pack 'calc': this zsh-vi-mode was installed without its packs"
  zs_stop
  command rm -rf $dir
}

# --- argument ------------------------------------------------------------

test_argument_text_objects() {
  zs_reset $'echo "hello world" \'a b\' end' 8 n
  zs_keys 'cia"x"<Esc>'
  assert_eq "$zs_buffer" $'echo "x" \'a b\' end' 'cia: the whole quoted argument'
  zs_keys 'Wdaa'
  assert_eq "$zs_buffer" 'echo "x" end' 'daa: with the space after it'
  zs_keys '$daa'
  assert_eq "$zs_buffer" 'echo "x"' 'daa on the last one: with the space before it'
  zs_reset 'ls   -la' 3 n
  zs_keys 'yia'
  zs_eval 'out=$CUTBUFFER'
  assert_eq "${zs_v[out]}" '-la' 'on a space: the next argument'
  zs_reset 'echo foo bar' 5 n
  zs_keys 'diw'
  assert_eq "$zs_buffer" 'echo  bar' "the built-in iw still works"
  zs_reset 'cat a\ b ~/x end' 9 n
  zs_keys 'daa'
  assert_eq "$zs_buffer" 'cat a\ b end' 'daa after a word with a \, on one with a ~'
  zs_reset 'cat a\ b end' 5 n
  zs_keys 'ciax<Esc>'
  assert_eq "$zs_buffer" 'cat x end' 'cia on a word with a \'
}

# --- calc ----------------------------------------------------------------

test_calc_works_out_arithmetic() {
  zs_reset 'dd bs=1024*64 count=2' 6 n
  zs_keys 'g=iW'
  assert_eq "$zs_buffer" 'dd bs=65536 count=2' "only the expression"
  zs_reset 'sleep $((60*15)) && echo 7/2' 0 n
  zs_keys 'g=='
  assert_eq "$zs_buffer" 'sleep $((900)) && echo 3.5' "the line, with decimals"
  zs_reset 'a 1+1 b 2*3' 2 n
  zs_keys 'g=iWWW.'
  assert_eq "$zs_buffer" 'a 2 b 6' ". repeats it"
  zs_reset 'ls -la' 0 n
  zs_keys 'g=='
  assert_eq "$zs_buffer" 'ls -la' "nothing to work out"
}

test_calc_works_out_a_line_starting_with_equals() {
  zs_run 'ZVM_CALC_LAST='
  zs_run '= 2*(3+4)'
  zs_wait_output $'\r14\r\n' || return
  zs_eval 'out=${history[$(( HISTCMD - 1 ))]}'
  assert_eq "${zs_v[out]}" '= 2*(3+4)' "in the history as typed"
  zs_run '= *2'
  zs_wait_output $'\r28\r\n' || return
  zs_run '= _ / 8'
  zs_wait_output $'\r3.5\r\n' || return
  zs_run 'ZVM_CALC_REGISTER=a'
  zs_run '= 5*5'
  zs_wait_output $'\r25\r\n' || return
  zs_eval 'out=${ZVM_REGISTERS[a]}'
  assert_eq "${zs_v[out]}" 25 "in ZVM_CALC_REGISTER too"
  zs_run 'ZVM_CALC_REGISTER='
}

test_calc_line_errors_and_other_lines() {
  zs_run '= 1/0'
  # (the message by the zsh build)
  zs_wait_output 'calc: ' || return
  assert_true eval '[[ $ZS_OUT == *"calc: "("not a finite number: inf"|"division by zero")* ]]'
  zs_run 'print -r -- still here'
  zs_wait_output 'still here' || return
  # (=word, no space: run as zsh does)
  zs_run '=true && print -r -- ran'
  zs_wait_output $'\r\nran\r\n'
}

test_calc_shows_the_result_as_you_type() {
  zs_reset '' 0 i
  zs_mark
  zs_type '= 6*7'
  assert_contains "$ZS_OUT" '= 42' "under the line"
  zs_mark
  zs_type '+'
  assert_not_contains "$ZS_OUT" '= 42 ' "nothing for 6*7+"
}

# A slow calculator on PATH, logging what it is asked (slow_calc_asked)
slow_calc() {
  mkdir -p $ZS_DIR/slowcalc
  print -r -- '#!/bin/sh
for a; do e=$a; done
echo "$e" >> "${0%/*}/asked"
sleep 0.3
echo "= got:$e"' > $ZS_DIR/slowcalc/numbat
  chmod +x $ZS_DIR/slowcalc/numbat
  : > $ZS_DIR/slowcalc/asked
  zs_run "path=($ZS_DIR/slowcalc \$path); hash -r; ZVM_CALC_ENGINE=numbat $1"
}
slow_calc_done() {
  zs_run "path=(\${path:#$ZS_DIR/slowcalc}); hash -r; ZVM_CALC_ENGINE=auto; ZVM_CALC_DELAY=0.1"
}

test_calc_asks_a_calculator_once_typing_stops() {
  slow_calc
  zs_reset '' 0 i
  zs_mark
  zs_keys '= 5 abcd<BS><BS><BS>'
  zs_wait_output 'got: 5 a' || { slow_calc_done; return; }
  local -a asked=(${(f)"$(<$ZS_DIR/slowcalc/asked)"})
  assert_eq "$asked" ' 5 a' "the line at the end only"
  slow_calc_done
}

test_calc_asks_a_calculator_one_at_a_time_without_a_delay() {
  # (keys held down start no job each, and the answer at the end is for
  # the line as it is)
  slow_calc 'ZVM_CALC_DELAY=0'
  zs_reset '' 0 i
  zs_mark
  zs_keys '= 5 abcd<BS><BS><BS>'
  zs_wait_output 'got: 5 a' || { slow_calc_done; return; }
  local -a asked=(${(f)"$(<$ZS_DIR/slowcalc/asked)"})
  assert_true test $#asked -le 3
  assert_eq "${asked[-1]}" ' 5 a' "the line at the end asked last"
  slow_calc_done
}

test_calc_units_with_numbat() {
  (( ${+commands[numbat]} )) || { skip "numbat isn't installed"; return; }
  zs_run '= 5 tons * 10m/s^2'
  zs_wait_output 'Force' || return
  assert_contains "$ZS_OUT" 'tonne' "as numbat read it"
  zs_run '= _ * 120ft -> kWh'
  zs_wait_output 'Torque' || return
  assert_contains "$ZS_OUT" 'kilowatthour' "_ is the last result, with its unit"
  zs_reset '' 0 i
  zs_mark
  zs_type '= 5 km to mi'
  # (shown as you type, from the background)
  zs_wait_output '= 3.10686 mi'
}

test_calc_works_out_the_expression_register() {
  zs_reset 'echo ' 4 n
  zs_keys '"=2*21<CR>p'
  assert_eq "$zs_buffer" 'echo 42' '"=2*21<CR>p'
  zs_keys '"=*2<CR>p'
  assert_eq "$zs_buffer" 'echo 4284' "an operator first: on from the last result"
  zs_reset 'sleep x' 6 n
  zs_keys ':s/x/<C-r>=60*15<CR>/<CR>'
  assert_eq "$zs_buffer" 'sleep 900' "<C-r>= on the : line"
  zs_reset 'echo ' 5 i
  zs_eval 'out=${widgets[$(bindkey -M viins "^R" | cut -d" " -f2)]}'
  assert_ne "${zs_v[out]}" 'user:zvm_calc_ctrl_r' "Ctrl-R of insert mode left alone"
}

# The guide's insert-mode Ctrl-R {register}, as the guide has it
test_calc_insert_mode_ctrl_r_of_the_guide() {
  local guide=$(<$ZT_ROOT/docs/guide/packs.md) code= fence='```'
  local head='function insert_register() {'
  code=${guide#*${fence}zsh$'\n'$head}
  [[ $code != $guide ]] || { assert_eq '' 'the recipe' "the guide has it"; return; }
  code=$head${code%%$'\n'$fence*}
  zs_run "$code"
  zs_run 'bind_insert_register'
  zs_reset 'echo ' 5 i
  zs_keys '<C-r>=2*21<CR>'
  assert_eq "$zs_buffer" 'echo 42' "Ctrl-R ="
  zs_keys ' <C-r>=*2<CR>'
  assert_eq "$zs_buffer" 'echo 42 84' "on from the last result"
  zs_keys ' <C-r>=1<Esc>'
  assert_eq "$zs_buffer" 'echo 42 84 ' "Esc cancels"
  zs_reset 'foo ' 0 n
  zs_keys '"ayiwA<C-r>a'
  assert_eq "$zs_buffer" 'foo foo' "Ctrl-R a"
}

# --- case ----------------------------------------------------------------

test_case_converts_names() {
  zs_reset 'export myApiKey=1' 10 n
  zs_keys 'cru'
  assert_eq "$zs_buffer" 'export MY_API_KEY=1' "cru, on the name under the cursor"
  assert_eq "$zs_cursor" 7 "the cursor at its start"
  zs_keys 'crs'
  assert_eq "$zs_buffer" 'export my_api_key=1' "crs"
  zs_keys 'crc'
  assert_eq "$zs_buffer" 'export myApiKey=1' "crc"
  zs_reset 'run --dry_run' 4 n
  zs_keys 'crk'
  assert_eq "$zs_buffer" 'run --dry-run' "crk keeps the dashes of an option"
  zs_reset 'run --dry_run' 3 n
  zs_keys 'crk'
  assert_eq "$zs_buffer" 'run --dry_run' "on a blank: nothing"
  zs_reset 'a_b c_d' 0 n
  zs_keys 'crcw.'
  assert_eq "$zs_buffer" 'aB cD' ". repeats it"
  zs_reset 'a_b c_d' 0 n
  zs_keys 'vecfoo<Esc>'
  assert_eq "$zs_buffer" 'foo c_d' "c in visual mode, as before"
  zs_reset $'x\ny' 1 n
  zs_keys 'crs'
  assert_eq "$zs_buffer" $'x\ny' "no name: nothing"
}

# --- exchange ------------------------------------------------------------

test_exchange_two_words() {
  zs_reset 'cp foo bar' 3 n
  zs_keys 'cxiw'
  assert_eq "$zs_buffer" 'cp foo bar' "marked only"
  zs_keys 'wcxiw'
  assert_eq "$zs_buffer" 'cp bar foo' "swapped"
  zs_reset 'cp foo bar' 7 n
  zs_keys 'cxiwbcxiw'
  assert_eq "$zs_buffer" 'cp bar foo' "the other way round"
}

test_exchange_style_with_a_hex_color() {
  # zsh before 5.7 has no #rrggbb colors: it reads the style back as none
  autoload -Uz is-at-least
  is-at-least 5.7 || { skip "zsh before 5.7 has no #rrggbb colors"; return; }
  zs_start 'ZVM_EXCHANGE_STYLE="bg=#3a3a3a"' 'ZVM_PACKS=(exchange)' || return
  zs_reset 'a b c' 0 n
  zs_keys 'cxiw'
  assert_eq "${#zs_region_highlight}" 1 'marked: highlighted'
  zs_keys 'cxc'
  assert_eq "${#zs_region_highlight}" 0 'cxc: the highlight goes'
}

test_exchange_lines_and_clear() {
  zs_reset $'one\ntwo' 0 n
  zs_keys 'cxxjcxx'
  assert_eq "$zs_buffer" $'two\none' "cxx"
  zs_reset 'a b c' 0 n
  zs_keys 'cxiwcxcwcxiw'
  assert_eq "$zs_buffer" 'a b c' "cxc forgets the first"
  zs_keys 'wcxiw'
  assert_eq "$zs_buffer" 'a c b'
}

# --- replace -------------------------------------------------------------

test_replace_a_word_with_a_register() {
  zs_reset 'echo foo bar' 5 n
  zs_eval 'zvm_register_set a "X"'
  zs_keys '"agriw'
  assert_eq "$zs_buffer" 'echo X bar'
  zs_keys 'w.'
  assert_eq "$zs_buffer" 'echo X X' ". with the same register"
}

test_replace_keeps_the_register() {
  zs_reset 'echo foo bar' 0 n
  zs_keys 'yiwwgriw'
  assert_eq "$zs_buffer" 'echo echo bar'
  zs_keys 'wgriw'
  assert_eq "$zs_buffer" 'echo echo echo' "the text replaced didn't go into it"
}

test_replace_lines_and_selection() {
  zs_reset $'a\nb\nc' 0 n
  zs_eval 'zvm_register_set \" "new" line'
  zs_keys 'jgrr'
  assert_eq "$zs_buffer" $'a\nnew\nc' "grr"
  zs_reset 'abcdef' 1 n
  zs_eval 'zvm_register_set \" "X"'
  zs_keys 'vlgr'
  assert_eq "$zs_buffer" 'aXdef' "in visual mode"
}

# --- switch --------------------------------------------------------------

test_switch_cycles_words() {
  zs_reset 'curl -X GET api' 8 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'curl -X POST api' "Ctrl-A"
  zs_keys '<C-x><C-x>'
  assert_eq "$zs_buffer" 'curl -X DELETE api' "Ctrl-X goes round"
  zs_reset 'deploy --env dev' 13 n
  zs_keys '2<C-a>'
  assert_eq "$zs_buffer" 'deploy --env prod' "a count, in lowercase"
  zs_reset 'Debug' 0 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'Info' "a capital first is kept"
}

test_switch_dates_and_versions() {
  zs_reset 'git log --since 2026-12-30' 25 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'git log --since 2026-12-31' "a day"
  assert_eq "$zs_cursor" 25 "the cursor stays on the day"
  zs_keys '3<C-a>'
  assert_eq "$zs_buffer" 'git log --since 2027-01-03' "a count, by the calendar"
  zs_keys '<C-x>'
  assert_eq "$zs_buffer" 'git log --since 2027-01-02'
  zs_keys '.'
  assert_eq "$zs_buffer" 'git log --since 2027-01-01' ". repeats it"
  zs_reset 'docker pull app:v1.9.3' 18 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'docker pull app:v1.10.0' "a version: the parts after it at 0"
  zs_keys '2<C-a>'
  assert_eq "$zs_buffer" 'docker pull app:v1.12.0' "a count on the same part"
  zs_reset 'ssh 10.0.0.5' 11 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'ssh 10.0.0.6' "an address: its number, as before"
}

test_switch_switches_what_the_core_used_to() {
  zs_reset 'if true && x' 3 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'if false && x' "a boolean"
  zs_reset 'if true && x' 8 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'if true || x' "an operator"
  zs_reset 'Monday Jan' 0 n
  zs_keys '<C-a>w<C-x>'
  assert_eq "$zs_buffer" 'Tuesday Dec' "a weekday and a month"
  zs_reset 'true 5' 0 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'false 5' "the word before the number"
}

test_switch_groups_of_your_own() {
  zs_eval 'ZVM_SWITCH_GROUPS+=("red green blue")'
  zs_reset 'color red' 6 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'color green'
  zs_reset 'echo true' 5 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'echo false' "the built-in switches still work"
}

test_switch_groups_in_a_zshrc() {
  # (in .zshrc, before the pack is loaded: a group of yours, a longer one
  # of its own, and its y/n and t/f taken out once it is loaded)
  ZS_DUMP_VARS=(out)
  zs_start 'ZVM_PACKS=(switch)' \
    "ZVM_SWITCH_GROUPS+=('red green blue' 'dev test staging prod')" \
    "zvm_after_init_commands+=('ZVM_SWITCH_GROUPS=(\${ZVM_SWITCH_GROUPS:#(y n|t f)})')" ||
    return
  zs_reset 'color red' 6 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'color green' "a group of yours"
  zs_reset 'deploy dev' 7 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'deploy test' "yours comes first"
  zs_reset 'echo true y' 10 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'echo true y' "y/n taken out"
  zs_reset 'echo true y' 5 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'echo false y' "the rest of its own"
}

# --- split -------------------------------------------------------------

test_split_at_the_operators_and_back() {
  zs_reset 'a | b && (c; d) || e; f' 0 n
  zs_keys 'gS'
  assert_eq "$zs_buffer" $'a |\n  b &&\n  (c; d) ||\n  e\nf' "after |, && and ||; ; ends a line; ( ) kept"
  assert_eq "$zs_cursor" 0
  zs_keys 'j'
  zs_keys 'gS'
  assert_eq "$zs_buffer" $'a | b && (c; d) || e\nf' "joined back, from any of its lines"
  zs_keys 'u'
  assert_eq "$zs_buffer" $'a |\n  b &&\n  (c; d) ||\n  e\nf' "u undoes it"
}

test_split_a_command_at_its_options() {
  zs_reset '  docker run --rm -v "a b":/x $(pwd) img' 5 n
  zs_keys 'gS'
  assert_eq "$zs_buffer" $'  docker run \\\n    --rm \\\n    -v "a b":/x $(pwd) img' "\\ ending each line, the indent kept"
  zs_keys 'jjgS'
  assert_eq "$zs_buffer" '  docker run --rm -v "a b":/x $(pwd) img' "joined back"
  zs_mark
  zs_reset 'ls' 0 n
  zs_keys 'gS'
  assert_contains "$ZS_OUT" 'split: nothing to split'
  assert_eq "$zs_buffer" 'ls'
}

test_split_repeats() {
  zs_reset $'git log --oneline -n 5\necho a | cat' 0 n
  zs_keys 'gS'
  zs_keys 'G.'
  assert_eq "$zs_buffer" $'git log \\\n  --oneline \\\n  -n 5\necho a |\n  cat' ". splits the next"
}
