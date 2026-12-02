# Convert Vim key notation (e.g. `ci"Z<Esc>`, `<C-a>`, `<Home>`) into
# the bytes a terminal sends.
#
# The result is stored in the array `reply`, split into chunks that end
# right after each lone <Esc>. The session driver pauses between chunks
# so an Esc followed by another key isn't read as an Alt-key sequence,
# like a human typing.

zt_keys_to_chunks() {
  local keys=$1 out= tok lower
  reply=()
  while [[ -n $keys ]]; do
    if [[ $keys == '<'*'>'* && ${keys%%>*} != *'<'*'<'* ]]; then
      tok=${keys%%>*}; tok=${tok#<}
      lower=${(L)tok}
      case $lower in
        esc)        out+=$'\e'; reply+=("$out"); out=;;
        cr|enter|return) out+=$'\r';;
        bs)         out+=$'\x7f';;
        tab)        out+=$'\t';;
        space)      out+=' ';;
        lt)         out+='<';;
        bar)        out+='|';;
        bslash)     out+='\';;
        del)        out+=$'\e[3~';;
        home)       out+=$'\e[H';;
        end)        out+=$'\e[F';;
        up)         out+=$'\e[A';;
        down)       out+=$'\e[B';;
        right)      out+=$'\e[C';;
        left)       out+=$'\e[D';;
        c-?)
          local c=${tok[3]}
          case $c in
            '[') out+=$'\e'; reply+=("$out"); out=;;
            '@') out+=$'\0';;
            *)   out+=${(#)$(( ##${(U)c} - 64 ))};;
          esac
          ;;
        m-?|a-?)    out+=$'\e'${tok[3]};;
        *)
          # Not a known key name: treat `<` literally
          out+='<'; keys=${keys:1}; continue
          ;;
      esac
      keys=${keys#*>}
    else
      out+=${keys[1]}
      keys=${keys:1}
    fi
  done
  [[ -n $out ]] && reply+=("$out")
  return 0
}
