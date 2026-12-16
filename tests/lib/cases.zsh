# Vim behaviour case files (tests/vim/*.cases).
#
# Each case is one line:
#
#   <keys> <cursor> <buffer>
#
# - keys:   Vim notation, no literal spaces (use <Space>), e.g. ci"Z<Esc>
# - cursor: 0-based offset into the buffer, where the case starts
#           (always in normal mode, like opening a file in Vim)
# - buffer: the rest of the line; \n, \t and \\ escapes are decoded
#
# Expected results live in the matching *.expected file, generated from
# real Neovim by tests/vim/generate.zsh (`make fixtures`). Don't edit it.
#
# Directives apply to the next case:
#   @expect <cursor> <mode> <buffer>   hand-written expectation, used
#                                      instead of Neovim's (for zvm-only
#                                      features, or a documented difference)
#   @note <text>                       why the case is special
#   @known-bug <description>           expected to fail until fixed (xfail)
# File-level directive:
#   @setup <zsh code>                  run before the plugin is sourced
#   @vim-plugin <owner/repo>@<commit> load this Vim plugin in Neovim when
#                                      generating expectations (cloned into
#                                      tests/.deps by generate.zsh)
#   @nvim-cmd <ex command>             run in Neovim before each case when
#                                      generating expectations (e.g. to
#                                      match an option set with @setup)
#   @nvim-defaults                     keep Neovim's default mappings
#                                      (e.g. [<Space>) when generating
#                                      expectations; they are cleared
#                                      otherwise, to compare with Vim

typeset -ga ZC_KEYS ZC_CUR ZC_RAW ZC_EXPECT ZC_NOTE ZC_BUG ZC_LNO ZC_SETUP ZC_VIM_PLUGINS ZC_NVIM_CMDS
typeset -g ZC_NVIM_DEFAULTS

zt_parse_cases() {
  local file=$1 line expect= note= bug= keys cur rest
  integer lno=0
  ZC_KEYS=() ZC_CUR=() ZC_RAW=() ZC_EXPECT=() ZC_NOTE=() ZC_BUG=() ZC_LNO=() ZC_SETUP=() ZC_VIM_PLUGINS=() ZC_NVIM_CMDS=() ZC_NVIM_DEFAULTS=
  while IFS= read -r line || [[ -n $line ]]; do
    (( lno++ ))
    [[ -z ${line//[[:space:]]/} || $line == '#'* ]] && continue
    case $line in
      '@expect '*) expect=${line#@expect }; continue;;
      '@note '*)   note=${line#@note }; continue;;
      '@known-bug '*) bug=${line#@known-bug }; continue;;
      '@setup '*)  ZC_SETUP+=("${line#@setup }"); continue;;
      '@vim-plugin '*) ZC_VIM_PLUGINS+=("${line#@vim-plugin }"); continue;;
      '@nvim-defaults') ZC_NVIM_DEFAULTS=1; continue;;
      '@nvim-cmd '*) ZC_NVIM_CMDS+=("${line#@nvim-cmd }"); continue;;
      '@'*)        print -u2 "$file:$lno: unknown directive: $line"; continue;;
    esac
    keys=${line%%[[:space:]]*}
    rest=${line#$keys}; rest=${rest##[[:space:]]#}
    cur=${rest%%[[:space:]]*}
    rest=${rest#$cur}; rest=${rest#[[:space:]]}
    if [[ $cur != <-> ]]; then
      print -u2 "$file:$lno: bad case (cursor must be a number): $line"
      continue
    fi
    ZC_KEYS+=("$keys") ZC_CUR+=("$cur") ZC_RAW+=("$rest")
    ZC_EXPECT+=("$expect") ZC_NOTE+=("$note") ZC_BUG+=("$bug") ZC_LNO+=($lno)
    expect= note= bug=
  done < $file
}

# Decode \n, \t, \\ escapes of a buffer field.
zt_decode() {
  REPLY=${(g:e:)1}
}

# Encode a buffer for the *.expected file.
zt_encode() {
  local s=$1
  s=${s//\\/\\\\}
  s=${s//$'\n'/\\n}
  s=${s//$'\t'/\\t}
  REPLY=$s
}

# zt_case_key <keys> <cursor> <raw-buffer>
zt_case_key() {
  REPLY="$1"$'\t'"$2"$'\t'"$3"
}

# Load <file>.expected into the assoc ZC_EXPECTED: case-key -> "cur mode enc-buffer"
typeset -gA ZC_EXPECTED
zt_load_expected() {
  local file=$1 line k c r ec em eb tab=$'\t'
  ZC_EXPECTED=()
  [[ -f $file ]] || return 0
  while IFS=$'\t' read -r k c r ec em eb; do
    [[ -z $k || $k == '#'* ]] && continue
    ZC_EXPECTED[$k$tab$c$tab$r]="$ec $em $eb"
  done < $file
}
