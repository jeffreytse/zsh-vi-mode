# The sort pack: gs{motion}, gss and gs in visual mode sort words, a list's
# items or lines.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() { zs_start 'ZVM_PACKS=(sort)'; }
teardown_file() { zs_stop; }

test_words() {
  zs_reset 'apt install zsh git  curl' 12 n
  zs_keys 'gs$'
  assert_eq "$zs_buffer" 'apt install curl git  zsh' 'gs$: the words, the blanks between them kept'
  assert_eq "$zs_cursor" 12
  zs_reset 'cmd z "y x" a' 4 n
  zs_keys 'gs$'
  assert_eq "$zs_buffer" 'cmd "y x" a z' 'a quoted word is one'
  zs_reset 'c b a' 0 n
  zs_keys 'gss'
  assert_eq "$zs_buffer" 'a b c' 'gss: the line'
  zs_reset 'ls z\ y b\ x a' 3 n
  zs_keys 'gs$'
  assert_eq "$zs_buffer" 'ls a b\ x z\ y' 'words with a \ in them'
}

test_by_character_codes() {
  # (as Vim's :sort, whatever the locale: the session's is UTF-8)
  zs_reset 'ls b a B _d' 3 n
  zs_keys 'gs$'
  assert_eq "$zs_buffer" 'ls B _d a b'
  zs_reset 'ls é z' 3 n
  zs_keys 'gs$'
  assert_eq "$zs_buffer" 'ls z é' 'é after z, as its code'
}

test_list_items() {
  zs_reset 'deploy --only=web,db,api' 9 n
  zs_keys 'gsiW'
  assert_eq "$zs_buffer" 'deploy --only=api,db,web' 'gsiW: the items, the name= kept in front'
  zs_reset 'pick web, db, api' 5 n
  zs_keys 'gs$'
  assert_eq "$zs_buffer" 'pick api, db, web' 'gs$: the blanks after the commas kept'
  zs_reset 'X=b,a,' 0 n
  zs_keys 'gs$'
  assert_eq "$zs_buffer" 'X=a,b,' 'an empty item stays last'
}

test_lines() {
  zs_reset $'b\nc\na\nz' 0 n
  zs_keys 'gs2j'
  assert_eq "$zs_buffer" $'a\nb\nc\nz' 'gs2j: three lines'
  zs_reset $'b\na' 0 n
  zs_keys '2gss'
  assert_eq "$zs_buffer" $'a\nb' '2gss'
}

test_visual_and_repeat() {
  zs_reset 'x c b a' 2 n
  zs_keys 'v$gs'
  assert_eq "$zs_buffer" 'x a b c' 'gs in visual mode'
  zs_reset $'c b a\nz y x' 0 n
  zs_keys 'gssj.'
  assert_eq "$zs_buffer" $'a b c\nx y z' '. repeats it'
}

test_flags() {
  zs_start 'ZVM_PACKS=(sort)' 'ZVM_SORT_FLAGS=n' || return
  zs_reset 'x10 x2 x1' 0 n
  zs_keys 'gss'
  assert_eq "$zs_buffer" 'x1 x2 x10' 'n: by the numbers'
}

test_surround_prefix_gs() {
  ZS_DUMP_VARS=(out)
  zs_start 'ZVM_VI_SURROUND_BINDKEY=s-prefix' 'ZVM_VI_SURROUND_PREFIX=gs' 'ZVM_PACKS=(sort)' || return
  zs_run 'print -r -- $ZVM_EXTENSIONS_FAILED'
  zs_reset 'a"b"' 1 n
  zs_keys 'gsd"'
  assert_eq "$zs_buffer" 'ab' 'gsd is still the surround'
}
