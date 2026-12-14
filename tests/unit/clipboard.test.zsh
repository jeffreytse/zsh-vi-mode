# System clipboard backend detection (zvm_clipboard_detect) and OSC 52.
#
# Each test puts fake clipboard tools in an empty directory and makes it
# the whole PATH, so only the tools the test creates exist.

source $ZT_PLUGIN

setup() {
  STUBS=$(mktemp -d "${TMPDIR:-/tmp}/zvm-stubs.XXXXXX")
  unset WAYLAND_DISPLAY DISPLAY TMUX
  ZVM_CLIPBOARD_COPY_CMD= ZVM_CLIPBOARD_PASTE_CMD=
}

teardown() {
  command rm -rf -- $STUBS
}

# stub <name> [script-body]  -- create a fake executable
stub() {
  print -r -- "#!/bin/sh"$'\n'"${2:-exit 0}" > $STUBS/$1
  chmod +x $STUBS/$1
}

detect() {
  local -x PATH=$STUBS
  zvm_clipboard_detect
  REPLY="$ZVM_CLIPBOARD_COPY_CMD | $ZVM_CLIPBOARD_PASTE_CMD"
}

test_nothing_available() {
  detect
  assert_eq "$REPLY" " | "
  local -x PATH=$STUBS
  assert_false zvm_clipboard_available
}

test_macos_pbcopy() {
  stub pbcopy; stub pbpaste
  detect
  assert_eq "$REPLY" "env -u LC_ALL LC_CTYPE=UTF-8 pbcopy | env -u LC_ALL LC_CTYPE=UTF-8 pbpaste"
}

test_functions_are_not_clipboard_tools() {
  # A pbcopy function (or alias) can't run through env as the commands
  # found do: the next tool found is used instead (#420)
  pbcopy() { :; }; pbpaste() { :; }
  alias pbcopy=true pbpaste=true
  stub wl-copy; stub wl-paste
  WAYLAND_DISPLAY=wayland-0
  detect
  unfunction pbcopy pbpaste; unalias pbcopy pbpaste
  assert_eq "$REPLY" "wl-copy --type text/plain | wl-paste --no-newline"
}

test_wayland_wl_clipboard() {
  stub wl-copy; stub wl-paste
  WAYLAND_DISPLAY=wayland-0
  detect
  assert_eq "$REPLY" "wl-copy --type text/plain | wl-paste --no-newline"
}

test_wl_clipboard_needs_wayland_display() {
  stub wl-copy; stub wl-paste
  detect
  assert_eq "$REPLY" " | "
}

test_wayland_wayclip() {
  stub waycopy; stub waypaste
  WAYLAND_DISPLAY=wayland-0
  detect
  assert_eq "$REPLY" "waycopy | waypaste"
}

test_x11_xsel_when_it_works() {
  stub xsel 'exit 0'
  DISPLAY=:0
  detect
  assert_eq "$REPLY" "xsel --clipboard -i | xsel --clipboard -o"
}

test_x11_broken_xsel_falls_back_to_xclip() {
  stub xsel 'exit 1'
  stub xclip
  DISPLAY=:0
  detect
  assert_eq "$REPLY" "xclip -selection clipboard | xclip -selection clipboard -o"
}

test_x11_tools_need_display() {
  stub xclip
  detect
  assert_eq "$REPLY" " | "
}

test_lemonade() {
  stub lemonade
  detect
  assert_eq "$REPLY" "lemonade copy | lemonade paste"
}

test_win32yank() {
  stub win32yank.exe
  detect
  assert_eq "$REPLY" "win32yank.exe -i --crlf | win32yank.exe -o --lf"
}

test_wsl_clip_exe() {
  stub clip.exe; stub powershell.exe
  detect
  assert_eq "${REPLY%% |*}" "clip.exe"
  assert_contains "$REPLY" "powershell.exe -NoProfile -NoLogo -Command Get-Clipboard"
}

test_termux() {
  stub termux-clipboard-set; stub termux-clipboard-get
  detect
  assert_eq "$REPLY" "termux-clipboard-set | termux-clipboard-get"
}

test_tmux_new_enough_forwards_to_system_clipboard() {
  stub tmux 'echo "tmux 3.4"'
  TMUX=/tmp/tmux-1/default,1,0
  detect
  assert_eq "${REPLY%% |*}" "tmux load-buffer -w -"
}

test_tmux_old_version() {
  # (no load-buffer -w nor refresh-client -l before 3.2: the buffer alone)
  stub tmux 'echo "tmux 3.1c"'
  TMUX=/tmp/tmux-1/default,1,0
  detect
  assert_eq "$REPLY" "tmux load-buffer - | tmux save-buffer -"
}

test_tmux_new_enough_fetches_system_clipboard_to_paste() {
  stub tmux 'echo "tmux 3.4"'
  TMUX=/tmp/tmux-1/default,1,0
  detect
  assert_eq "${REPLY#*| }" "tmux refresh-client -l && sleep 0.05; tmux save-buffer -"
}

test_tmate_by_its_socket() {
  stub tmate; stub tmux 'echo "tmux 3.4"'
  TMUX=/tmp/tmate-1000/abc,12,0
  detect
  assert_eq "$REPLY" "tmate load-buffer - | tmate save-buffer -"
}

test_tmate_without_tmux() {
  stub tmate
  TMUX=/run/user/1000/sock,12,0
  detect
  assert_eq "$REPLY" "tmate load-buffer - | tmate save-buffer -"
}

test_tmux_over_tmate_in_a_tmux_session() {
  stub tmate; stub tmux 'echo "tmux 3.1c"'
  TMUX=/tmp/tmux-1/default,1,0
  detect
  assert_eq "$REPLY" "tmux load-buffer - | tmux save-buffer -"
}

test_tmate_needs_TMUX() {
  stub tmate
  detect
  assert_eq "$REPLY" " | "
}

test_tmux_buffer_without_x_or_wayland() {
  # X and Wayland tools without a display aren't used: tmux's buffer is
  stub xclip; stub wl-copy; stub wl-paste; stub tmux 'echo "tmux 3.1c"'
  TMUX=/tmp/tmux-1/default,1,0
  detect
  assert_eq "$REPLY" "tmux load-buffer - | tmux save-buffer -"
}

test_tmux_needs_TMUX() {
  stub tmux 'echo "tmux 3.4"'
  detect
  assert_eq "$REPLY" " | "
}

test_priority_follows_neovim() {
  # pbcopy wins over everything; wl-copy over xclip when both apply
  stub pbcopy; stub pbpaste; stub wl-copy; stub wl-paste; stub xclip
  WAYLAND_DISPLAY=wayland-0 DISPLAY=:0
  detect
  assert_eq "${REPLY%% |*}" "env -u LC_ALL LC_CTYPE=UTF-8 pbcopy"
  command rm $STUBS/pbcopy $STUBS/pbpaste
  ZVM_CLIPBOARD_COPY_CMD= ZVM_CLIPBOARD_PASTE_CMD=
  detect
  assert_eq "${REPLY%% |*}" "wl-copy --type text/plain"
}

test_user_commands_are_kept() {
  stub pbcopy; stub pbpaste
  ZVM_CLIPBOARD_COPY_CMD='my-copy' ZVM_CLIPBOARD_PASTE_CMD='my-paste'
  local -x PATH=$STUBS
  zvm_clipboard_detect
  assert_eq "$ZVM_CLIPBOARD_COPY_CMD | $ZVM_CLIPBOARD_PASTE_CMD" "my-copy | my-paste"
}

test_one_user_command_is_kept() {
  # The other is detected, and copying needs no paste command (#349)
  ZVM_CLIPBOARD_COPY_CMD='my-copy'
  detect
  assert_eq "$REPLY" "my-copy | "
  () {
    local -x PATH=$STUBS
    assert_true zvm_clipboard_available copy
    assert_false zvm_clipboard_available paste
  }
  stub pbcopy; stub pbpaste
  ZVM_CLIPBOARD_COPY_CMD='my-copy' ZVM_CLIPBOARD_PASTE_CMD=
  detect
  assert_eq "$REPLY" "my-copy | env -u LC_ALL LC_CTYPE=UTF-8 pbpaste"
  ZVM_CLIPBOARD_COPY_CMD= ZVM_CLIPBOARD_PASTE_CMD='my-paste'
  detect
  assert_eq "$REPLY" "env -u LC_ALL LC_CTYPE=UTF-8 pbcopy | my-paste"
}

test_copy_buffer_with_a_copy_command_alone() {
  ZVM_SYSTEM_CLIPBOARD_ENABLED=true ZVM_CLIPBOARD_USE_OSC52=false
  ZVM_CLIPBOARD_COPY_CMD="cat > $STUBS/copied"
  CUTBUFFER=hello
  local -x PATH=$STUBS:/usr/bin:/bin
  zvm_clipboard_copy_buffer
  assert_eq "$(<$STUBS/copied)" hello
}

test_osc52_sequence() {
  unset TMUX ZVM_CLIPBOARD_OSC52_TMUX
  assert_eq "$(zvm_clipboard_copy_osc52 hello)" $'\e]52;c;aGVsbG8=\a'
}

test_osc52_wraps_for_tmux() {
  TMUX=/tmp/tmux-1/default,1,0
  ZVM_CLIPBOARD_OSC52_TMUX=
  assert_eq "$(zvm_clipboard_copy_osc52 hello)" $'\ePtmux;\e\e]52;c;aGVsbG8=\a\e\\'
}

test_osc52_tmux_forced_on() {
  unset TMUX
  ZVM_CLIPBOARD_OSC52_TMUX=true
  assert_eq "$(zvm_clipboard_copy_osc52 hello)" $'\ePtmux;\e\e]52;c;aGVsbG8=\a\e\\'
}

test_osc52_tmux_forced_off() {
  TMUX=/tmp/tmux-1/default,1,0
  ZVM_CLIPBOARD_OSC52_TMUX=false
  assert_eq "$(zvm_clipboard_copy_osc52 hello)" $'\e]52;c;aGVsbG8=\a'
}

test_copy_buffer_does_nothing_when_disabled() {
  stub pbcopy "cat > $STUBS/copied"; stub pbpaste
  ZVM_SYSTEM_CLIPBOARD_ENABLED=false
  CUTBUFFER=hello
  local -x PATH=$STUBS
  zvm_clipboard_copy_buffer
  assert_false test -e $STUBS/copied
}

test_copy_buffer_sends_cutbuffer() {
  stub pbcopy "cat > $STUBS/copied"; stub pbpaste
  ZVM_SYSTEM_CLIPBOARD_ENABLED=true ZVM_CLIPBOARD_USE_OSC52=false
  CUTBUFFER=hello
  local -x PATH=$STUBS:/usr/bin:/bin
  zvm_clipboard_copy_buffer
  assert_eq "$(<$STUBS/copied)" hello
}

test_osc52_long_text_on_one_line() {
  # base64 breaking its output into lines (GNU's does) (#349)
  unset TMUX ZVM_CLIPBOARD_OSC52_TMUX
  stub base64 'printf "aGVs\nbG8=\n"'
  local -x PATH=$STUBS:/usr/bin:/bin
  assert_eq "$(zvm_clipboard_copy_osc52 hello)" $'\e]52;c;aGVsbG8=\a'
}
