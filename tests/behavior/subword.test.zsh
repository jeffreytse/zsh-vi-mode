# The subword pack: \w \b \e and i\w a\w on the parts of a name (myApiKey,
# user_id, --dry-run, HTTPServer).

source $ZT_ROOT/tests/lib/session.zsh

setup_file() { zs_start 'ZVM_PACKS=(subword)'; }
teardown_file() { zs_stop; }

test_motions() {
  zs_reset 'export myApiKey=1' 7 n
  zs_keys '<bslash>w'
  assert_eq "$zs_cursor" 9 '\w: Api'
  zs_keys '<bslash>w'
  assert_eq "$zs_cursor" 12 '\w: Key'
  zs_keys '<bslash>b'
  assert_eq "$zs_cursor" 9 '\b: Api'
  zs_keys '<bslash>e'
  assert_eq "$zs_cursor" 11 '\e: the end of Api'
  zs_keys '<bslash>e'
  assert_eq "$zs_cursor" 14 '\e: the end of Key'
  zs_reset 'HTTPServer user_id' 0 n
  zs_keys '3<bslash>w'
  assert_eq "$zs_cursor" 16 '3\w: HTTP, Server, user, id'
}

test_operators() {
  zs_reset 'export myApiKey=1' 9 n
  zs_keys 'd<bslash>w'
  assert_eq "$zs_buffer" 'export myKey=1' 'd\w: up to the next part'
  zs_reset 'export myApiKey=1' 9 n
  zs_keys 'c<bslash>eUrl<Esc>'
  assert_eq "$zs_buffer" 'export myUrlKey=1' 'c\e: through the end of the part'
  zs_reset 'export myApiKey=1' 12 n
  zs_keys 'd<bslash>b'
  assert_eq "$zs_buffer" 'export myKey=1' 'd\b'
}

test_text_objects() {
  zs_reset 'export myApiKey=1' 10 n
  zs_keys 'ci<bslash>wUrl<Esc>'
  assert_eq "$zs_buffer" 'export myUrlKey=1' 'ci\w'
  zs_reset 'git log --dry-run' 13 n
  zs_keys 'da<bslash>w'
  assert_eq "$zs_buffer" 'git log --dry' 'da\w on the last part: the - before it'
  zs_reset 'select user_id' 8 n
  zs_keys 'da<bslash>w'
  assert_eq "$zs_buffer" 'select id' 'da\w: the _ after it'
  zs_reset 'select user_id' 8 n
  zs_keys 'vi<bslash>wy'
  assert_eq "$zs_cutbuffer" 'user' 'vi\w in visual mode'
  zs_reset 'a_b c_d' 0 n
  zs_keys 'da<bslash>w<bslash>w.'
  assert_eq "$zs_buffer" 'b d' '. repeats it'
}

test_another_leader() {
  zs_start 'ZVM_LEADER=,' 'ZVM_PACKS=(subword)' || return
  zs_reset 'myApiKey' 0 n
  zs_keys ',w'
  assert_eq "$zs_cursor" 2 ',w'
  zs_keys 'di,w'
  assert_eq "$zs_buffer" 'myKey' 'di,w'
}
