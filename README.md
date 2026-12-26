<div align="center">
  <a href="https://github.com/jeffreytse/zsh-vi-mode">
    <img alt="vi-mode →~ zsh" src="https://user-images.githubusercontent.com/9413601/103399068-46bfcb80-4b7a-11eb-8741-86cff3d85a69.png" width="600">
  </a>
  <p> 💻 A better and friendly vi(vim) mode plugin for ZSH.  </p>

  <br> <h1>⚒️  Zsh Vi Mode ⚒️</h1>

</div>



<h4 align="center">
  <a href="https://www.zsh.org/" target="_blank"><code>ZSH</code></a> plugin for Agnosticism.
</h4>

<p align="center">

  <a href="https://github.com/sponsors/jeffreytse">
    <img src="https://img.shields.io/static/v1?label=sponsor&message=%E2%9D%A4&logo=GitHub&link=&color=greygreen"
      alt="Donate (GitHub Sponsor)" />
  </a>

  <a href="https://github.com/jeffreytse/zsh-vi-mode/releases">
    <img src="https://img.shields.io/github/v/release/jeffreytse/zsh-vi-mode?color=brightgreen"
      alt="Release Version" />
  </a>

  <a href="https://github.com/jeffreytse/zsh-vi-mode/actions/workflows/test.yml?query=branch%3Amaster">
    <img src="https://img.shields.io/github/actions/workflow/status/jeffreytse/zsh-vi-mode/test.yml?branch=master&label=tests"
      alt="Tests" />
  </a>

  <a href="https://github.com/jeffreytse/zsh-vi-mode/actions/workflows/test.yml?query=branch%3Amaster">
    <img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fjeffreytse%2Fzsh-vi-mode%2Fbadges%2Fcoverage.json"
      alt="Function Coverage" />
  </a>

  <a href="#-requirements">
    <img src="https://img.shields.io/badge/zsh-%E2%89%A5%205.3-brightgreen?logo=gnu-bash&logoColor=white"
      alt="Zsh 5.3 or later" />
  </a>

  <a href="https://opensource.org/licenses/MIT">
    <img src="https://img.shields.io/badge/License-MIT-brightgreen.svg"
      alt="License: MIT" />
  </a>

  <a href="#-why-zvm">
    <img src="https://img.shields.io/badge/made%20for-vimers-brightgreen?logo=vim&logoColor=white"
      alt="Made for Vimers" />
  </a>

  <a href="https://liberapay.com/jeffreytse">
    <img src="http://img.shields.io/liberapay/goal/jeffreytse.svg?logo=liberapay"
      alt="Donate (Liberapay)" />
  </a>

  <a href="https://patreon.com/jeffreytse">
    <img src="https://img.shields.io/badge/support-patreon-F96854.svg?style=flat-square"
      alt="Donate (Patreon)" />
  </a>

  <a href="https://ko-fi.com/jeffreytse">
    <img height="20" src="https://ko-fi.com/img/githubbutton_sm.svg"
      alt="Donate (Ko-fi)" />
  </a>

</p>

<div align="center">
  <h4>
    <a href="https://zsh-vi-mode.jeffreytse.net">Website</a> |
    <a href="#-features">Features</a> |
    <a href="#%EF%B8%8F-installation">Install</a> |
    <a href="#-usage">Usage</a> |
    <a href="#-credits">Credits</a> |
    <a href="#-license">License</a>
  </h4>
</div>

<div align="center">
  <sub>Built with ❤︎ by
  <a href="https://jeffreytse.net">jeffreytse</a> and
  <a href="https://github.com/jeffreytse/zsh-vi-mode/graphs/contributors">contributors </a>
</div>
<br>

> 🧙 **Check out my new project — [Grimoire](https://github.com/jeffreytse/grimoire)**:
> a free, open-source package manager for best practices — 1000+ skills across 26
> domains (engineering, law, finance, design, health, and more), each sourced from a
> real institution or study. Install once, and your AI routes to the right skill
> automatically. ⭐ Star it if you find it useful!

<img alt="Zsh Vi-mode Demo" src="https://user-images.githubusercontent.com/9413601/105746868-f3734a00-5f7a-11eb-8db5-22fcf50a171b.gif" />

## 🤔 Why ZVM?
<!-- #region why-zvm -->

Maybe you have experienced the default Vi mode in Zsh, after turning on
the default Vi mode, you gradually found that it had many problems, some
features were not perfect or non-existent, and some behaviors even were
different from the native Vi(Vim) mode.

Although the default Vi mode was a bit embarrassing and unpleasant, you
kept on using it and gradually lost your interest on it after using for
a period of time. Eventually, you disappointedly gave up.

You never think of the Vi mode for a long time, one day you accidentally
discovered this plugin, you read here and realize that this plugin is to
solve the above problems and make you fall in love to Vi mode again. A
smile suddenly appeared on your face like regaining a good life.

> If winter comes, can spring be far behind?


<!-- #endregion why-zvm -->

## ✨ Features
<!-- #region features -->

- 🌟 Pure Zsh's script without any third-party dependencies.
- 🎉 Better experience with the near-native vi(vim) mode.
- ⌛ Lower delay and better response (Mode switching speed, etc.).
- ✏️  Mode indication with different cursor styles.
- 🧮 Cursor movement (Navigation).
- 📝 Insert & Replace (Insert mode).
- 💡 Text Objects (A word, inner word, etc.).
- 🔎 Searching history.
- ❇️  Undo, Redo, Cut, Copy, Paste, and Delete.
- 🗂️ Registers (`"a`–`"z`, `"A`–`"Z` to append, `"0`, `"1`–`"9`, `"-`, `"_`, `"+` and `"*`; `"=` with the `calc` pack).
- 🧱 Visual block mode (`ctrl-v`): insert, append or change on many lines at once.
- #️⃣ Comment out lines with `gc{motion}` and `gcc`, as in Neovim.
- 🪐 Better surrounds functionality (Add, Replace, Delete, Move Around, and Highlight).
- 🧽 Switch keywords (Increase/Decrease Number, Boolean, Weekday, Month, etc.).
- ⚙️  Open under cursor URL or file path with charming `gx`.
- 🖋️ Edit current command line in an external editor with `vv`.
- 📖 Read the man page of the command under the cursor with `K`, at the option under it.
- 💬 Command line with `:` (`:w`, `:r`, `:s/a/b/g`, ranges...), as Vim's Ex commands.
- 🪀 Repeating command such as `10p` and `4fa`.
- 📒 System clipboard integration (Copy/Paste).

Coming from Zsh's own vi mode or another vi-mode plugin? See the
[comparison](#-comparison).

<!-- #endregion features -->

## 💼 Requirements
<!-- #region requirements -->

ZSH: >= 5.3.0

<!-- #endregion requirements -->

## 🛠️ Installation
<!-- #region installation -->

#### Using [Antigen](https://github.com/zsh-users/antigen)

Bundle `zsh-vi-mode` in your `.zshrc`

```shell
antigen bundle jeffreytse/zsh-vi-mode
```

#### Using [zplug](https://github.com/b4b4r07/zplug)
Load `zsh-vi-mode` as a plugin in your `.zshrc`

```shell
zplug "jeffreytse/zsh-vi-mode"
```

#### Using [zgen](https://github.com/tarjoilija/zgen)

Include the load command in your `.zshrc`

```shell
zgen load jeffreytse/zsh-vi-mode
```

#### Using [zinit](https://github.com/zdharma-continuum/zinit)

Include the load command in your `.zshrc`

```shell
zinit ice depth=1
zinit light jeffreytse/zsh-vi-mode
```

Note: the use of `depth=1` ice is optional, other types of ice are neither
recommended nor officially supported by this plugin.

#### As an [Oh My Zsh!](https://github.com/robbyrussell/oh-my-zsh) custom plugin

Clone `zsh-vi-mode` into your custom plugins repo

```shell
git clone https://github.com/jeffreytse/zsh-vi-mode \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-vi-mode
```
Then load as a plugin in your `.zshrc`

```shell
plugins+=(zsh-vi-mode)
```

Keep in mind that plugins need to be added before `oh-my-zsh.sh` is sourced.

#### Using [Antibody](https://getantibody.github.io/)

Add `zsh-vi-mode` to your plugins file (e.g. `~/.zsh_plugins.txt`)

```shell
jeffreytse/zsh-vi-mode
```

#### Using [sheldon](https://github.com/rossmacarthur/sheldon)

Add `zsh-vi-mode` to `~/.config/sheldon/plugins.toml` manually or with command:

```shell
sheldon add zsh-vi-mode --github jeffreytse/zsh-vi-mode
```

#### Using [Zap](https://github.com/zap-zsh/zap)

Load `zsh-vi-mode` as a plugin in your `.zshrc`

```shell
plug "jeffreytse/zsh-vi-mode"
```

#### Using [Zim](https://github.com/zimfw/zimfw)

Load `zsh-vi-mode` as a plugin in your `.zimrc`

```shell
zmodule jeffreytse/zsh-vi-mode
```

#### Using [Homebrew](https://brew.sh/)

For Homebrew users, you can install it through the following command

```shell
brew install zsh-vi-mode
```

Then source it in your `.zshrc` (or `.bashrc`)

```shell
source $(brew --prefix)/opt/zsh-vi-mode/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
```

#### Arch Linux (AUR)

For Arch Linux users, you can install it through the following command

```shell
yay -S zsh-vi-mode
```

or the latest update (unstable)

```shell
yay -S zsh-vi-mode-git
```

Then source it in your `.zshrc` (or `.bashrc`)

```shell
source /usr/share/zsh/plugins/zsh-vi-mode/zsh-vi-mode.plugin.zsh
```

#### Nix

For users of Nix, as of [e7e3480530b34a9fe8cb52963ec2cf66e6707e15](https://github.com/NixOS/nixpkgs/commit/e7e3480530b34a9fe8cb52963ec2cf66e6707e15) you can source the plugin through the following configuration

```nix
programs = {
  zsh = {
    interactiveShellInit = ''
      source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
    '';
  };
};
```
  
Or if you prefer `home-manager`:

```nix
home-manager.users.[your username] = { pkgs, ... }: {
  programs = {
    zsh = {
      initExtra = ''
        source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
      '';
    };
  };
};
```

You can also use `home-manager`'s built-in "plugin" feature:

```nix
home-manager.users.[your username] = { pkgs, ... }: {
  programs = {
    zsh = {
      plugins = [
        {
          name = "vi-mode";
          src = pkgs.zsh-vi-mode;
          file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
        }
      ];
    };
  };
};
```

#### Gentoo Linux

Available in [dm9pZCAq overlay](https://github.com/gentoo-mirror/dm9pZCAq)

```shell
eselect repository enable dm9pZCAq
emerge --sync dm9pZCAq
emerge app-shells/zsh-vi-mode
```

Then source it in your `.zshrc` (or `.bashrc`)

```shell
source /usr/share/zsh/site-contrib/zsh-vi-mode/zsh-vi-mode.plugin.zsh
```

#### Manually

Clone this repository somewhere (`$HOME/.zsh-vi-mode` for example)

```shell
git clone https://github.com/jeffreytse/zsh-vi-mode.git $HOME/.zsh-vi-mode
```
Then source it in your `.zshrc` (or `.bashrc`)

```shell
source $HOME/.zsh-vi-mode/zsh-vi-mode.plugin.zsh
```

<!-- #endregion installation -->

## Packaging Status
<!-- #region packaging-status -->

[![Packaging status](https://repology.org/badge/vertical-allrepos/zsh-vi-mode.svg?exclude_unsupported=1)](https://repology.org/project/zsh-vi-mode/versions)

<!-- #endregion packaging-status -->

## 📚 Usage
<!-- #region usage-intro -->

Use `ESC` or `CTRL-[` to enter `Normal mode`.

The keys below are for `Normal mode`, unless a section says otherwise (see
[Insert mode](#insert-mode) for the keys of `Insert mode`).

But some people may like the custom escape key such as `jj`, `jk` and so on,
if you want to custom the escape key, you can learn more from [here](#custom-escape-key).

<!-- #endregion usage-intro -->

History
-------
<!-- #region history -->

- `ctrl-p`   : Previous command in history
- `ctrl-n`   : Next command in history
- `ctrl-x .` : Insert the last word of history commands
- `/`        : Search backward in history
- `n`        : Repeat the last `/`

`alt-.` (insert the last word, as in Zsh's emacs mode) isn't bound by
default: the terminal sends it as escape and then `.`, which is how Vim
users leave insert mode and repeat the last change. To use it, bind it in
your `.zshrc`, in insert mode and, appending after the cursor, in normal
mode:

```zsh
bindkey -M viins '\e.' insert-last-word

function append-last-word() { (( ++CURSOR )); zle insert-last-word }
zle -N append-last-word
bindkey -M vicmd '\e.' append-last-word
```

Pressing it again inserts the last word of an earlier command instead.

`/` is Zsh's own vi search, which finds the match once you press `Enter`.
To see matches as you type, as with `ctrl-r` (and `incsearch` in Vim),
bind `/` and `?` to Zsh's incremental search; `ctrl-r` then steps to the
next older match, and `Enter` runs it:

```zsh
function zvm_after_lazy_keybindings() {
  bindkey -M vicmd '/' history-incremental-search-backward
  bindkey -M vicmd '?' history-incremental-search-forward
}
```

To have `/` and `?` search the buffer instead, as in Vim (the command
being edited, all its lines), set `ZVM_VI_SEARCH_IN_BUFFER` (before
zsh-vi-mode is loaded, or in `zvm_config`):

```zsh
ZVM_VI_SEARCH_IN_BUFFER=true
```

Then, in `Normal mode` and `Visual mode`:

- `/foo` and `Enter`: Move to the next `foo` in the buffer (a Vim pattern,
  with `^` and `$` matching at each line, wrapping around at the end; with
  a count, the count-th one)
- `?foo` and `Enter`: Move to the previous `foo`
- `n` / `N`: Repeat the last search, the same / the other way

`ctrl-r` and `ctrl-s` still search the history.

<!-- #endregion history -->

Mode indicators
---------------
<!-- #region mode-indicators -->

`Normal mode` is indicated with block style cursor, and `Insert mode` with
beam style cursor by default.

<!-- #endregion mode-indicators -->

Vim edition
-----------
<!-- #region vim-edition -->

In `Normal mode` you can use `vv` to edit current command line in an editor
(e.g. `vi`/`vim`/`nvim`...), because it is bound to the `Visual mode`.

You can change the editor by `ZVM_VI_EDITOR` option, by default it is
`$EDITOR`.

Vim, Neovim and Emacs open with the cursor where it was on the command
line, as with Zsh's own `edit-command-line`. Other editors open at the
start of the file.

<!-- #endregion vim-edition -->

Movement
--------
<!-- #region movement -->

- `$`   : To the end of the line
- `^`   : To the first non-blank character of the line
- `0`   : To the first character of the line
- `w`   : [count] words forward
- `W`   : [count] WORDS forward
- `e`   : Forward to the end of word [count] inclusive
- `E`   : Forward to the end of WORD [count] inclusive
- `b`   : [count] words backward
- `B`   : [count] WORDS backward
- `t{char}`   : Till before [count]'th occurrence of {char} to the right
- `T{char}`   : Till before [count]'th occurrence of {char} to the left
- `f{char}`   : To [count]'th occurrence of {char} to the right
- `F{char}`   : To [count]'th occurrence of {char} to the left
- `;`   : Repeat latest f, t, F or T [count] times
- `,`   : Repeat latest f, t, F or T in opposite direction
- `gj`  : [count] rows down on the screen, through a long line that wraps
- `gk`  : [count] rows up on the screen, through a long line that wraps
- `K`   : Open the man page of the command under the cursor, at its option (see [Man Page](#man-page))

A word is made of letters, digits and `_` by default. Set
`ZVM_VI_WORD_CHARS` to choose its characters, like Vim's `'iskeyword'`: a
bracket expression without its brackets. It applies to `w`, `e`, `b`, `ge`,
`iw`, `aw`, `ctrl-w` in insert mode and `ctrl-r ctrl-w` on the `:` line.

```zsh
# _ is a word boundary: w stops at each part of FOO_BAR
ZVM_VI_WORD_CHARS='[:alnum:]'

# - is a word character: foo-bar is one word
ZVM_VI_WORD_CHARS='[:alnum:]_-'
```

After an operator (`c`, `d`, `y`, `g~`, `gu`, `gU`...), typing `v`, `V` or
`ctrl-v` before the motion forces it, as in Vim (`:help o_v`):

- `v` : Characterwise: an exclusive motion becomes inclusive and an
  inclusive one exclusive, a linewise one exclusive (`dvb` deletes the
  word before the cursor and the character under it)
- `V` : Linewise (`dVw` deletes the whole line)
- `ctrl-v` : Blockwise, from the cursor to where the motion goes
  (`d<ctrl-v>j` deletes the column of the cursor on this line and the next)

<!-- #endregion movement -->

Insertion
---------
<!-- #region insertion -->

- `i`   : Insert text before the cursor
- `I`   : Insert text before the first character in the line
- `a`   : Append text after the cursor
- `A`   : Append text at the end of the line
- `o`   : Insert new command line below the current one
- `O`   : Insert new command line above the current one
- `]<Space>` : Add [count] blank lines below the current line, staying in
  `Normal mode` (as Neovim)
- `[<Space>` : Add [count] blank lines above the current line, staying in
  `Normal mode` (as Neovim)

<!-- #endregion insertion -->

Insert mode
-----------
<!-- #region insert-mode -->

`Insert mode` keeps the editing keys of Zsh's emacs mode and readline:

- `ctrl-a`   : To the start of the line
- `ctrl-e`   : To the end of the line
- `ctrl-b`   : One character backward
- `ctrl-f`   : One character forward
- `ctrl-w`   : Delete the word before the cursor
- `ctrl-u`   : Delete from the start of the line to the cursor
- `ctrl-k`   : Delete from the cursor to the end of the line
- `ctrl-y`   : Put back the text deleted last with `ctrl-w`, `ctrl-u` or `ctrl-k`
- `ctrl-_`   : Undo
- `ctrl-p`   : Previous command in history
- `ctrl-n`   : Next command in history
- `ctrl-r`   : Search backward in history
- `ctrl-s`   : Search forward in history
- `ctrl-x .` : Insert the last word of history commands
- `Home`, `End`, `Delete` : To the start or end of the line, delete the
  character under the cursor (in `Normal mode` too)

To move by word without leaving `Insert mode`, bind keys of your own, e.g.
`ctrl-left` and `ctrl-right` (as most terminals send them) to the moves of
`b` and `w`:

```zsh
function zvm_after_init() {
  bindkey -M viins '^[[1;5D' vi-backward-word
  bindkey -M viins '^[[1;5C' vi-forward-word
}
```

The `alt-` keys of readline (`alt-f`, `alt-b`, `alt-d`...) aren't bound,
since the terminal sends them as `ESC` and then the key, which is how
`Insert mode` is left. They can be bound too, in the same `zvm_after_init`:
an `alt-` key comes in at once, so `ESC` typed on its own still leaves
`Insert mode`.

```zsh
  bindkey -M viins '\ef' forward-word
  bindkey -M viins '\eb' backward-word
  bindkey -M viins '\ed' kill-word
```

<!-- #endregion insert-mode -->

Visual block
------------
<!-- #region visual-block -->

`ctrl-v` in `Normal mode` selects a block: the same columns on several
lines, as in Vim. Move with any motion; `$` takes every line to its end.
`V` switches to `Visual line mode` and back (`ctrl-v` again, or `ESC`,
leaves it).

- `I{text}<ESC>` : Insert the text before the block, on every line of it
  (lines too short to reach the block are left alone)
- `A{text}<ESC>` : Append the text after the block, on every line (short
  lines are padded with spaces; after `$`, at the end of each line)
- `c{text}<ESC>` : Change the block to the text, on every line (also `s`)
- `C{text}<ESC>` : Change from the block to the end of every line
- `d` / `x` : Delete the block
- `D`   : Delete from the block to the end of every line
- `y`   : Yank the block; `p` and `P` put it back as a block
- `p` / `P` : Put over the block
- `r{char}` : Replace every character of the block
- `~` / `u` / `U` : Switch case / lowercase / uppercase the block
- `o` / `O` : To the other corner of the block / on the same line
- `.`   : Repeat the change on a block as large, from the cursor

For example, to put `# ` before lines: `ctrl-v`, `j` (as many lines as
needed), `I# <ESC>` (or comment them out with `gc`, see below).

The text typed is copied to the other lines when you leave
`Insert mode`, as in Vim, unless it went onto more than one line.

<!-- #endregion visual-block -->

Comment out lines
-----------------
<!-- #region comment -->

As in Neovim, `gc` comments out lines with `#`, or takes the comments
out, on whole lines:

- `gcc` : Comment out the line (`3gcc`: 3 lines)
- `gc{motion}` : Comment out the lines of a motion or text object (`gcj`,
  `gcip`, `gcG`)
- `gc` : Comment out the selected lines, in `Visual mode`
- `.` : Repeat it

The lines get `# ` at the smallest indent among them, unless all of them
(blank ones aside) are commented already: then `#` and one space after
it are taken out. For a commented-out line to do nothing when you run
it, turn on comments in the interactive shell (or it runs a command named
`#`):

```zsh
setopt interactive_comments
```

<!-- #endregion comment -->

Surround
--------
<!-- #region surround -->

There are 2 kinds of keybinding mode for surround operating, default is
`classic` mode, you can choose the mode by setting `ZVM_VI_SURROUND_BINDKEY`
option.

It follows [vim-surround](https://github.com/tpope/vim-surround):

1. `classic` mode (verb->s->surround)

- `ys{motion}"` : Add `"` around a motion or text object (`ysiw"`)
- `yss"`  : Add `"` around the current line
- `S"`    : Add `"` for visual selection
- `cs"'`  : Change `"` to `'`
- `ds"`   : Delete `"`

 2. `s-prefix` mode (s->verb->surround)
- `sa{motion}"` : Add `"` around a motion or text object (`saiw"`)
- `sa"`   : Add `"` for visual selection
- `sd"`   : Delete `"`
- `sr"'`  : Change `"` to `'`

The prefix can be another key than `s` with `ZVM_VI_SURROUND_PREFIX`, to keep
`s` substituting as in Vim, e.g. `gs` for `gsa`, `gsd` and `gsr`:

```zsh
ZVM_VI_SURROUND_BINDKEY=s-prefix
ZVM_VI_SURROUND_PREFIX=gs
```

The surround can be:

- A closing bracket `)` `]` `}` `>` (or the aliases `b` `r` `B` `a`): no space
  is added, `ysiw)` => `(object)`
- An opening bracket `(` `[` `{` `<`: a space is added inside,
  `ysiw(` => `( object )`; changing from an opening bracket also drops the
  spaces inside, `cs(}` on `( object )` => `{object}`
- A tag: `t` or `<` asks for a tag name, `ysiwtem<CR>` => `<em>object</em>`;
  `dst` and `cst` work on the nearest tag
- A function call: `f` asks for a name, `ysiwfprint<CR>` => `print(object)`
- Quotes and any other character, put on both sides

Note that key sequences must be pressed in fairly quick succession to avoid a timeout. You may extend this timeout with the [`ZVM_KEYTIMEOUT` option](#readkey-engine).
  
#### How to select surround text object?

- `vi"`   : Select the text object inside the quotes
- `va(`   : Select the text object including the brackets
- `vib`, `vaB` : As in Vim, `b` is the same as `(` and `B` as `{`
  (also after an operator: `dib`, `caB`)

Then you can do any operation for the selection:

1. Add surrounds for text object

- `vi"` -> `S]` or `sa]` => `"object"` -> `"[object]"`
- `va"` -> `S]` or `sa]` => `"object"` -> `["object"]`
- `vi"` -> `S[` or `sa[` => `"object"` -> `"[ object ]"`

2. Delete/Yank/Change text object

- `di(` or `vi(` -> `d`
- `ca(` or `va(` -> `c`
- `yi(` or `vi(` -> `y`

<!-- #endregion surround -->

Increment and Decrement
--------
<!-- #region increment-decrement -->

In normal mode, `ctrl-a` adds one to the number at or after the cursor (on
the same line), and `ctrl-x` subtracts one, as in Vim and Neovim. A count
adds that much (`5 ctrl-a`), leading zeros are kept (`007` => `008`), and
`.` repeats it.

- `9` => `10`
- `aa99bb` => `aa100bb`
- `-1` => `0`
- `0xDe` => `0xdf` (the case of the last letter is kept)
- `0X9` => `0XA`
- `0b101` => `0b110`
- `100` (`ctrl-x`) => `99`
- `0` (`ctrl-x`) => `-1`
- `0x0` (`ctrl-x`) => `0xffffffffffffffff`

Which kinds of number it knows is `ZVM_NRFORMATS`, as Vim's `'nrformats'`:
a list separated by commas of

| Kind | What it changes | Example `ctrl-a` |
| --- | --- | --- |
| `bin` | binary numbers | `0b101` => `0b110` |
| `hex` | hexadecimal numbers | `0x0f` => `0x10` |
| `octal` | octal numbers: a leading `0` and only digits 0 to 7 | `007` => `010` |
| `alpha` | a single letter, which stops at `a` and `z` | `x` => `y` |
| `unsigned` | numbers without a sign: a `-` before one is left, and it stops at `0` | `x-5` => `x-6` |
| `blank` | a `-` is a sign only after a blank or at the start | `file-2` => `file-3` |

Decimal numbers are always changed. The default is `bin,hex`, as Neovim;
for Vim's default:

```zsh
ZVM_NRFORMATS=bin,octal,hex
```

Words such as `true` => `false`, `&&` => `||`, `Monday` => `Tuesday` and
`Jan` => `Feb` are switched by the [`switch` pack](#packs).

<!-- #endregion increment-decrement -->

System Clipboard
--------
<!-- #region system-clipboard -->

zsh-vi-mode can integrate with your system clipboard. This feature is disabled
by default. Therefore, you can't automatically copy to the system clipboard when
you stroke `yy`, `yw` and so on, but only allowed to paste from it. If you want
to enable this feature, you can set the option:

Enable:

```zsh
ZVM_SYSTEM_CLIPBOARD_ENABLED=true
```

Auto-detection (first match wins, same order as Neovim's clipboard provider):

- macOS: `pbcopy` and `pbpaste`
- Wayland (`$WAYLAND_DISPLAY` set): `wl-copy` and `wl-paste`, or `waycopy` and `waypaste`
- X11 (`$DISPLAY` set): `xsel` or `xclip`
- Remote: `lemonade`, `doitclient`
- Windows: `win32yank.exe`, `putclip`/`getclip` (Cygwin), `clip.exe` and
  `powershell.exe Get-Clipboard` (WSL), `clip` and `powershell` (Cygwin, MSYS2)
- Termux: `termux-clipboard-set` and `termux-clipboard-get`
- tmate or tmux (`$TMUX` set): their paste buffer, with `load-buffer` and
  `save-buffer`. This needs no X or Wayland, so it works on a server or a
  console. tmux 3.2 or later also passes the buffer to and from the system
  clipboard, when its `set-clipboard` option allows it.

Only installed programs are detected, not shell functions or aliases of these
names. To use a function of your own, name it in the override below.

Override commands:

```zsh
ZVM_CLIPBOARD_COPY_CMD='xclip -selection clipboard'
ZVM_CLIPBOARD_PASTE_CMD='xclip -selection clipboard -o'
```

One of them can be set alone: it's kept, and the other is detected (or left
unset, which only turns off that half, e.g. copying with no paste command).

To always use tmux's paste buffer, even where another tool is found (e.g. to
share it with tmux's copy mode):

```zsh
ZVM_CLIPBOARD_COPY_CMD='tmux load-buffer -'
ZVM_CLIPBOARD_PASTE_CMD='tmux save-buffer -'
```

With tmate, use `tmate` in place of `tmux`.

Keybindings:

- Normal: `gp` paste clipboard after cursor, `gP` before cursor
- Visual: `gp`/`gP` replace selection with clipboard

Note: `p`/`P` keep using ZLE's CUTBUFFER; `gp`/`gP` use the system clipboard.
The `"+` and `"*` registers are the system clipboard too, as in Vim (e.g.
`"+yy`, `"+p`), even when `ZVM_SYSTEM_CLIPBOARD_ENABLED` is off.

To keep the registers and the system clipboard apart, as many Neovim users
do, leave `ZVM_SYSTEM_CLIPBOARD_ENABLED` off: `y`, `d`, `c`... then only
fill the registers, and `"+y`, `"+p` work with the clipboard. Keys of your
own can type `"+` for you, e.g. `<Space>y` and `<Space>p`:

```zsh
# Copy to the system clipboard with <Space>y (<Space>yiw, <Space>yy, or
# <Space>y in visual mode), paste from it with <Space>p and <Space>P
function my_clipboard_yank() { zle -U -- '"+y' }
function my_clipboard_put_after() { zle -U -- '"+p' }
function my_clipboard_put_before() { zle -U -- '"+P' }

function zvm_after_lazy_keybindings() {
  zvm_define_widget my_clipboard_yank
  zvm_define_widget my_clipboard_put_after
  zvm_define_widget my_clipboard_put_before
  zvm_bindkey vicmd ' y' my_clipboard_yank
  zvm_bindkey visual ' y' my_clipboard_yank
  zvm_bindkey vicmd ' p' my_clipboard_put_after
  zvm_bindkey vicmd ' P' my_clipboard_put_before
}
```

Behavior:

- When enabled, yanks/deletes/changes that set CUTBUFFER also copy to the system clipboard
  (not those into the black hole register, `"_`).

WSL (Windows Subsystem for Linux):

```zsh
# Using Windows clipboard
ZVM_SYSTEM_CLIPBOARD_ENABLED=true
ZVM_CLIPBOARD_COPY_CMD='clip.exe'
ZVM_CLIPBOARD_PASTE_CMD='powershell.exe -NoProfile -Command Get-Clipboard'
```

or using win32yank:

```zsh
ZVM_CLIPBOARD_COPY_CMD='win32yank.exe -i --crlf'
ZVM_CLIPBOARD_PASTE_CMD='win32yank.exe -o --lf'
```

### OSC 52 (Remote Clipboard)

OSC 52 is an escape sequence that allows copying text to the clipboard over SSH or in tmux sessions without requiring X11 forwarding or other clipboard tools.

Enable OSC 52:

```zsh
ZVM_SYSTEM_CLIPBOARD_ENABLED=true
ZVM_CLIPBOARD_USE_OSC52=true
```

By default, the plugin automatically detects if you're in a tmux session (via the `$TMUX` variable) and wraps the escape sequence accordingly. You can control this behavior:

```zsh
# Always use tmux wrapping (even if not in tmux)
ZVM_CLIPBOARD_OSC52_TMUX=true

# Never use tmux wrapping (even if in tmux)
ZVM_CLIPBOARD_OSC52_TMUX=false

# Auto-detect (default behavior, check $TMUX variable)
ZVM_CLIPBOARD_OSC52_TMUX=
```

Note: OSC 52 requires your terminal emulator and tmux (if used) to support clipboard integration. Most modern terminals support this feature.

<!-- #endregion system-clipboard -->

Open Under Cursor
----------------
<!-- #region open-under-cursor -->

In `Normal mode`, you can use `gx` to open the URL or file path under the cursor.

- If the word under the cursor is a URL (starting with `http://`, `https://`, `ftp://`, `file://`), it will open in your default web browser.
- If the word under the cursor is a valid file or directory path, it will open with your system's default application for that file type.

The path is the shell word under the cursor, read as the shell would,
without running anything: quotes and backslashes are taken off
(`a\ file.txt`, `"a file.txt"`), a leading `~` and `$NAME` or `${NAME}`
are expanded, the part after an `=` is tried (`--out=build/a.o`), and so
is the path without a `:line` or `:line:column` after it (`main.c:12`).
When there is no such file, it says so: `E447: Can't find file "..."`.

The plugin automatically detects whether the text under the cursor is a URL or a file path and opens it accordingly using your system's default opener:

- **macOS**: `open`
- **Linux**: `xdg-open`
- **Windows**: You need to manually config, see below.

You can override the default open command by setting the `ZVM_OPEN_CMD` option.
Also, you can set the `ZVM_OPEN_URL_CMD` and `ZVM_OPEN_FILE_CMD` options to
specify different commands for opening URLs and files respectively.

Overriding commands example:

```zsh
# Override the default open command
ZVM_OPEN_CMD='xdg-open'

# Override the open command for URLs
ZVM_OPEN_URL_CMD='firefox'

# Override the open command for URLs on macOS
ZVM_OPEN_URL_CMD='open -a "Safari"'

# Override the open command for files
ZVM_OPEN_FILE_CMD='code'  # Open files with Visual Studio Code

# Override the open command for files on macOS
ZVM_OPEN_FILE_CMD='open -a "Visual Studio Code"'

# Override the open command for files on Windows
ZVM_OPEN_FILE_CMD='powershell.exe -Command "Start-Process code"'

# Override the open command for files on Windows using cmd
ZVM_OPEN_FILE_CMD='start code'
```

The command may also be a shell function of yours, given the path or URL
as its last argument, to choose how each one opens:

```zsh
function my_open() {
  if [[ -d $1 ]]; then
    open -a Finder "$1"
  elif [[ $1 == *.(png|jpg|pdf) ]]; then
    open -a Preview "$1"
  else
    code "$1"
  fi
}
ZVM_OPEN_FILE_CMD=my_open
```

It runs inside the line editor: to run a program in the terminal (an
editor, a pager), start it with `zle -I` and give it `</dev/tty`, then
`zle reset-prompt`.

For Windows users, you can create a script for opening on Windows, for example,
a script `/usr/local/bin/xdg-open` with content:

```sh
#!/usr/bin/env bash

# A Linux-like "xdg-open" command for WSL
# Supports: http, https, ftp, ftps, file URLs, local files and directories

if [ $# -eq 0 ]; then
  echo "Usage: open <file|dir|url>"
  exit 1
fi

for target in "$@"; do
  # If it is a URL (http, https, ftp, ftps, file)
  if [[ "$target" =~ ^(https?|ftps?|file):// ]]; then
    explorer.exe "$target"
    continue
  fi

  # Otherwise, treat as regular file or directory paths
  if [ -e "$target" ]; then
    win_path=$(wslpath -w "$target")
    explorer.exe "$win_path"
  else
    echo "open: $target not found"
  fi
done
```

And add executive permission:

```sh
sudo chmod +x /usr/local/bin/xdg-open
```

Then set the `ZVM_OPEN_CMD` option:

```zsh
ZVM_OPEN_CMD='/usr/local/bin/xdg-open'
```

Or you can use `cygstart` if you are using Cygwin:

```zsh
ZVM_OPEN_CMD='cygstart'
```

Or set the `cygstart` command as a alias as below:

```zsh
# Add a open alias to your .zshrc for Windows users
open='cygstart'
```

<!-- #endregion open-under-cursor -->

Man Page
--------
<!-- #region man-page -->

In `Normal mode`, you can use `K` to open the man page of the command under
the cursor, as Vim's `K` does:

- On the command (or its arguments), it opens the command's man page. For a
  subcommand with a page of its own, that page: `git commit` opens
  `git-commit`, `docker run` opens `docker-run`.
- On an option, it opens the page where the option is described: `-r`,
  `--color=always` (`--color`), `find -name`, and for combined options
  like `ls -la` the letter under the cursor (`-l` or `-a`).
- It finds the command in pipelines, lists (`;`, `&&`, `||`), command
  substitutions (`$(...)`, `` `...` ``, `<(...)`) and after `if`, `!`,
  `sudo`, `VAR=value` and so on. `[ ... ]` opens `test`.
- With a count, it opens the page of that section: `3K` on `printf` opens
  `man 3 printf`.
- In `Visual mode`, it opens the page of the text selected.

The pager is set by the `ZVM_VI_MAN_PAGER` option: a command (with its
arguments) or the name of a shell function. `less`, `nvim` and `vim` open the
page at the option; another command is used as man's pager, opening the
page at the top. By default, it is `nvim` or `vim` if `$MANPAGER` (or
`$PAGER`) is one, else `less`.

```zsh
# Read man pages in Neovim
ZVM_VI_MAN_PAGER=nvim

# less with options of your own
ZVM_VI_MAN_PAGER='less -R --mouse'
```

A shell function gets the page, the section (or nothing) and two patterns
finding the option (or nothing): an extended regular expression and the
same as a Vim regular expression, so any pager can open the page at the
option:

```zsh
# Open man pages with bat, at the option
function my_man_pager() {
  local page=$1 section=$2 regex=$3
  local line=1
  if [[ -n $regex ]]; then
    line=$(man $section $page | col -bx | grep -nE -m1 -- "$regex")
    line=${${line%%:*}:-1}
  fi
  man $section $page | col -bx | bat -l man -p --pager "less -R +${line}g"
}
ZVM_VI_MAN_PAGER=my_man_pager
```

You can also open the man page from insert mode, with the key set in the
`ZVM_VI_INSERT_MAN_BINDKEY` option (none by default), and in the emacs
keymap with `Ctrl-X k` (the `ZVM_EMACS_MAN_BINDKEY` option, empty for none):

```zsh
ZVM_VI_INSERT_MAN_BINDKEY='^K'
```

<!-- #endregion man-page -->

Command Line
------------
<!-- #region command-line -->

In `Normal mode`, `:` opens a command line, as Vim's Ex commands:

- `:w` saves the line in the history without running it and clears it
  (`Up` or `k` brings it back), `:w file` writes it to a file (`:w! file`
  overwrites one), `:w >> file` appends it, and `:w !cmd` gives it to a
  command as its input. `:wq` and `:x` write, then abandon the line.
- `:r file` puts the lines of a file below the line of the cursor, `:r !cmd`
  the output of a command (`:0r` above the first line).
- `:s/pattern/replacement/` replaces the first match on the line, with the
  flags `g` (every match) and `i` (ignoring case). The pattern is an
  extended regular expression; in the replacement, `&` is the match, `\1`
  to `\9` its groups and `\r` a new line.
- `:{N}` goes to the line `N` (`:$` to the last one), and `:q` abandons the
  line.
- `:cd dir` changes the directory, the line being typed kept and the prompt
  redrawn (`:cd` goes home, `:cd -` back), and `:pwd` shows it. The `jump`
  pack adds keywords to it.
- `:registers` (or `:display`) lists the registers that have text: their
  type (`c` characters, `l` lines), name and text; `:reg a1` only `"a` and
  `"1`.
- Commands take a range of lines: `:2,3s/a/b/`, `:%s/a/b/g` (every line),
  `:.,$w file`, `:.+1s/a/b/`. With a count, `3:` starts with `.,.+2`
  (three lines); in `Visual mode`, `:` starts with `'<,'>` (the lines of the
  selection).
- Any other name runs the widget of that name (e.g.
  `:backward-kill-word`), as Zsh's `execute-named-cmd` did on `:`.

You can also add commands of your own (see Custom commands); `:command`
lists them.

On the command line, `Enter` runs it, `Esc` or `Ctrl-C` cancel it,
`Backspace`, `Ctrl-W` and `Ctrl-U` delete, and `Up` and `Down` go through
the command lines run before (those starting with what was typed). As in
Vim, `Ctrl-R` inserts the word under the cursor (`Ctrl-R Ctrl-W`), the
`WORD` (`Ctrl-R Ctrl-A`) or a register (`Ctrl-R "`, `Ctrl-R a`, `Ctrl-R +`;
`Ctrl-R =` an expression, with the `calc` pack).
E.g. to replace every `darkman` on the line, with the cursor on one:
`:s/<C-r><C-w>/direnv/g`.

<!-- #endregion command-line -->

Custom Escape Key
--------
<!-- #region custom-escape-key -->

You can use below options to custom the escape key which could better match
your flavor, such as `jj` or `jk` and so on.

- `ZVM_VI_ESCAPE_BINDKEY`: The vi escape key in all modes (default is `^[`
  => `ESC`)
- `ZVM_VI_INSERT_ESCAPE_BINDKEY`: The vi escape key in insert mode (default
  is `$ZVM_VI_ESCAPE_BINDKEY`)
- `ZVM_VI_VISUAL_ESCAPE_BINDKEY`: The vi escape key in visual mode (default
  is `$ZVM_VI_ESCAPE_BINDKEY`)
- `ZVM_VI_OPPEND_ESCAPE_BINDKEY`: The vi escape key in operator pending mode
  (default is `$ZVM_VI_ESCAPE_BINDKEY`)

For example:

```zsh
# Only changing the escape key to `jk` in insert mode, we still
# keep using the default keybindings `^[` in other modes
ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
```

Several escape keys are separated by spaces (`Esc` keeps working too):

```zsh
ZVM_VI_INSERT_ESCAPE_BINDKEY='jk kj'
```

`ctrl-c` needs one more step: the terminal turns it into an interrupt
before the shell reads a key, and the interrupt drops the line. Turn that
off while you edit, and back on for the commands you run, so `ctrl-c` still
stops them:

```zsh
ZVM_VI_INSERT_ESCAPE_BINDKEY='^C'

autoload -Uz add-zsh-hook
ctrl_c_as_key() { stty intr undef }
ctrl_c_interrupts() { stty intr '^C' }
add-zsh-hook precmd ctrl_c_as_key
add-zsh-hook preexec ctrl_c_interrupts
```

<!-- #endregion custom-escape-key -->

Readkey Engine
--------
<!-- #region readkey-engine -->

This plugin lets you choose the readkey engine used to read and process
key events. Set it with the `ZVM_READKEY_ENGINE` option. The following
engines are supported:

- `ZVM_READKEY_ENGINE_NEX`: It is a better readkey engine to replace ZLE.
- `ZVM_READKEY_ENGINE_ZLE`: It is Zsh's default readkey engine (ZLE).
- `ZVM_READKEY_ENGINE_DEFAULT`: It is the default engine of this plugin
  (It's the NEX engine now).

The NEX is a better engine for reading and handling the key events than the
Zsh's ZLE engine: for example, it leaves insert mode as soon as the escape
key is pressed. Every test runs on both engines, and you can still change
back to Zsh's ZLE engine if you want.

For example:

```zsh
# Change to Zsh's default readkey engine
ZVM_READKEY_ENGINE=$ZVM_READKEY_ENGINE_ZLE
```

You can use `ZVM_KEYTIMEOUT` option to adjust the key input timeout for
waiting for next key, default is `0.4` seconds.

The escape key is a special case, it can be used standalone. NEX engine
waits for a period after receiving the escape character, to determine
whether it is standalone or part of an escape sequence. While waiting,
additional key presses make the escape key behave as a meta key. If no
other key presses come in, it is handled as a standalone escape.

For the NEX engine, we can use `ZVM_ESCAPE_KEYTIMEOUT` option to adjust
the waiting timeout for the escape key, default is `0.03` seconds.

The ZLE engine can't tell a standalone escape apart from the escape
sequences of arrow keys and bracketed paste any sooner, so it waits for
the whole `ZVM_KEYTIMEOUT` before leaving insert mode.

A key code that nothing is bound to, such as `alt-left` (`^[[1;3D`) or
`ctrl-right` (`^[[1;5C`), does nothing in either engine. An alt-chord the
terminal sends as escape and then a key (e.g. `alt-b` as `^[b`, or
`alt-left` as `^[^[[D` when iTerm2's option key sends `Esc+`) is escape
followed by that key, as in Vim: it leaves insert mode. Bind it to give it
a use of its own:

```zsh
bindkey -M viins '^[b' backward-word
bindkey -M viins '^[[1;5D' backward-word
```

<!-- #endregion readkey-engine -->

Configuration Function
--------
<!-- #region configuration-function -->

Since there are some config options relied to some variables defined in
the plugin, however, some not. We need to provide an unified config entry
function. The name of entry function is stored in an option called
`ZVM_CONFIG_FUNC` and default value is `zvm_config`, you can change to
others for fitting your flavor.

If this config function exists, it will be called automatically, you can
do some configurations in this aspect before you source this plugin. For
example:

```zsh
function zvm_config() {
  ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
  ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
}

source ~/zsh-vi-mode.zsh
```

<!-- #endregion configuration-function -->

Execute Extra Commands
--------
<!-- #region execute-extra-commands -->

This plugin has provided a mechanism to execute extra commands, and now
you have the below aspects for executing something:

```zsh
zvm_before_init_commands=()
zvm_after_init_commands=()
zvm_before_select_vi_mode_commands=()
zvm_after_select_vi_mode_commands=()
zvm_before_lazy_keybindings_commands=()
zvm_after_lazy_keybindings_commands=()
```

Key bindings of other plugins (e.g. `fzf`, `zsh-autocomplete`,
`zsh-history-substring-search`) and of your `.zshrc` are kept over this
plugin's own, whatever the order they are loaded in:

- a plain `bindkey KEY widget` (or `bindkey -s KEY text`) goes to the
  emacs keymap while this plugin hasn't started yet, and is kept for
  insert mode;
- bindings in `viins` and `vicmd` are kept for insert and normal mode,
  also those made after the plugin started, before its normal mode
  bindings (see [lazy keybindings](#lazy-keybindings)).

Only widgets defined with `zle -N` are kept this way, not zle's builtin
ones (e.g. a `bindkey -M viins '^R' history-incremental-search-backward`
of your own), which this plugin binds itself. A plain `bindkey` to a
builtin made after this plugin is sourced (e.g. `bindkey '^W'
forward-word` below the line that loads it) is kept for insert mode too.

To run something after the plugin has started (e.g. to bind a key over
it), use these hooks, as below:

```zsh
# Append a command directly
zvm_after_init_commands+=('[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh')
```

or

```zsh
# Define an init function and append to zvm_after_init_commands
function my_init() {
  [ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
}
zvm_after_init_commands+=(my_init)
```

or

```zsh
# The plugin will auto execute this zvm_after_init function
function zvm_after_init() {
  [ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
}
```

or if you are using the `zinit`:

```zsh
# For postponing loading `fzf`
zinit ice lucid wait
zinit snippet OMZP::fzf
```

By default, [the lazy keybindings feature](#lazy-keybindings) is enabled, all
the keybindings of `normal` and `visual` mode should be executed by the
`zvm_after_lazy_keybindings_commands`. For example:

```zsh
# The plugin will auto execute this zvm_after_lazy_keybindings function
function zvm_after_lazy_keybindings() {
  bindkey -M vicmd 's' your_normal_widget
  bindkey -M visual 'n' your_visual_widget
}
```

<!-- #endregion execute-extra-commands -->

Custom widgets and keybindings
--------
<!-- #region custom-widgets -->

This plugin has two functions for you to define custom widgets and keybindings.
In case of unnecessary problems, it is better to use them, especially when you
meet the key conflicts.

To define a custom widget, you should:

```zsh
# If [your_custom_widget] were ignored, it will be the same with <your_custom_widget>
zvm_define_widget <your_custom_widget> [your_custom_function]
```

To define a keybinding, you should:

```zsh
zvm_bindkey <keymap> <keys> <widget>
```

For example:

```zsh
# Your custom widget
function my_custom_widget() {
  echo 'Hello, ZSH!'
}

# The plugin will auto execute this zvm_after_lazy_keybindings function
function zvm_after_lazy_keybindings() {
  # Here we define the custom widget
  zvm_define_widget my_custom_widget

  # In normal mode, press Ctrl-E to invoke this widget
  zvm_bindkey vicmd '^E' my_custom_widget
}
```

`<Leader>` in the keys is the leader key, as in Vim's mappings: `\` by
default, or the key in `ZVM_LEADER`, set before the keys are bound (in
`zvm_config`), as Vim's `mapleader` is before a mapping is defined:

```zsh
function zvm_config() {
  ZVM_LEADER=' '    # Space, as many set Vim's
}
function zvm_after_lazy_keybindings() {
  zvm_define_widget my_custom_widget
  zvm_bindkey vicmd '<Leader>e' my_custom_widget   # Space e
}
```

Vim's own keys never start with the leader, so it is the place for keys
of your own and of extensions.

Motions and text objects bound in the operator pending keymap (`viopp`)
work with the `c`, `d` and `y` operators. A widget that only moves the
cursor is a motion: the text up to it is used, but not the character it
lands on, as in Vim. A widget that sets the region (`MARK` and `CURSOR`)
is a text object:

```zsh
# Around a pair of slashes, e.g. `da/` in `cd /usr/local/bin`
function select_around_slash() {
  local l=${BUFFER[(Ib:CURSOR+1:)/]} r=${BUFFER[(ib:CURSOR+2:)/]}
  MARK=$((l-1)); CURSOR=$((r-1))
}
zle -N select_around_slash
bindkey -M viopp 'a/' select_around_slash
bindkey -M visual 'a/' select_around_slash
```

The movement keys can be remapped too, e.g. for another keyboard layout.
Bind them in normal mode (`vicmd`) and visual mode (`visual`) in
`zvm_after_lazy_keybindings`; the operators (`d`, `c`, `y`, `>`...) follow
the normal mode ones. With `j`, `k`, `i` and `l` moving left, down, up and
right, and `h` entering insert mode:

```zsh
function zvm_after_lazy_keybindings() {
  bindkey -M vicmd j vi-backward-char
  bindkey -M vicmd k down-line-or-history
  bindkey -M vicmd i up-line-or-history
  bindkey -M vicmd l vi-forward-char
  bindkey -M vicmd h zvm_enter_insert_mode
  bindkey -M visual j vi-backward-char
  bindkey -M visual k down-line-or-history
}
```

Then `dj` deletes the character before the cursor, `dk` this line and the
next one, and `3j` moves three characters left. After an operator, `i` and
`a` are still text objects (`diw`, `ca"`); `i` is left out of visual mode
above to keep them there too (`viw`). An operator follows a key bound to
the motion of another key: `h`, `j`, `k`, `l`, `w`, `e`, `b`, `ge`, `W`,
`E`, `B`, `gE`, `0`, `$`, `^`, `gg` or `G` (e.g. `vi-forward-word`,
`vi-end-of-line`).

To let `.` repeat a widget that changes the line in normal or visual
mode, call `zvm_repeatable` in it (in visual mode, before leaving the
mode). The keys that ran it are typed again, with its count, or the count
given to `.`. A widget that reads more keys itself gives all of them:

```zsh
# gS<char> puts <char> around the character under the cursor; . repeats it
function wrap_char() {
  local c; read -k 1 c
  zvm_repeatable "gS$c"
  BUFFER=${BUFFER:0:$CURSOR}$c${BUFFER:$CURSOR:1}$c${BUFFER:$CURSOR+1}
  (( CURSOR += 3 ))
}
function zvm_after_lazy_keybindings() {
  zvm_define_widget wrap_char
  zvm_bindkey vicmd gS wrap_char
}
```

Widgets and operators can use the registers, as Vim's `getreg()`,
`setreg()` and `v:register`:

- `zvm_register_get <name>` puts the text of a register in `REPLY`, and
  its kind in `reply`: `char`, or `line` for whole lines (then without
  the last newline)
- `zvm_register_set <name> <text> [char|line]` puts text in it (`A`-`Z`
  append, `_` drops it, `+` and `*` copy it to the system clipboard)
- `zvm_register_name` puts in `REPLY` the register named for the key
  running now (`"x` before it), or `"` (the unnamed one) when none was;
  `.` repeats the change with it
- `zvm_register_expression` reads an expression on a line below and
  works it out into the `=` register (returning 1 when it was cancelled
  or failed), for `zvm_register_get =`

The names are those of Vim: `a`-`z`, `0`-`9`, `-`, `"`, `_`, `+` and `*`,
and `=` (read only). `"=` reads an expression on a line below, as `:` does,
and an extension works it out: the function `ZVM_EXPRESSION_FUNC` names
gets the expression, and puts its value in `REPLY` (or why it failed,
returning 1), as the `calc` pack does.
For example, `gs` saves the word under the cursor in the register named
before it (`"ags`), then `"ap` puts it:

```zsh
function save_word() {
  zvm_register_name
  zvm_register_set $REPLY "${LBUFFER##* }${RBUFFER%% *}"
}
function zvm_after_lazy_keybindings() {
  zvm_define_widget save_word
  zvm_bindkey vicmd gs save_word
}
```

You can also add operators of your own, as Vim's `operatorfunc` and `g@`
do. After its keys, an operator takes any motion or text object (yours
too), with counts (`2gcw`, `gc2w`) and forced motions, or its keys typed
twice for lines (`gcc` or `gcgc`). In visual mode it takes the selection,
and `.` repeats it:

```zsh
zvm_define_operator <keys> <function>
```

The function runs in normal mode, with the cursor at the start of the
text. It can change `BUFFER` and `CURSOR` (one `u` undoes it), and gets:

- `ZVM_OP_TYPE`: `char`, `line` or `block` (characterwise, linewise or
  blockwise, as Vim's `type` argument)
- `ZVM_OP_START`, `ZVM_OP_END`: where the text starts and ends in
  `BUFFER`, the end excluded; for `line`, whole lines without the last
  newline
- `ZVM_OP_BLOCK`: for `block`, where the block starts and ends on each
  line, in pairs
- `ZVM_OP_KEYS`: the operator's keys

For example, `gc` comments lines out (`gcc` this line, `gcip` the
paragraph, `gc2j` three lines):

```zsh
function comment_lines() {
  local -a lines=("${(@f)BUFFER}")
  local head=${BUFFER:0:$ZVM_OP_START}
  local text=${BUFFER:$ZVM_OP_START:$((ZVM_OP_END-ZVM_OP_START))}
  local -i first=$(( ${#${head//[^$'\n']}} + 1 )) i
  local -i last=$(( first + ${#${text//[^$'\n']}} ))
  for (( i = first; i <= last; i++ )); do lines[i]="# ${lines[i]}"; done
  BUFFER=${(F)lines}
}
zvm_define_operator gc comment_lines
```

<!-- #endregion custom-widgets -->

Custom commands
--------
<!-- #region custom-commands -->

You can add your own commands to the `:` command line, as Vim's
`:command` does. The name starts with an uppercase letter (then letters
and digits), so it never clashes with a built-in command:

```zsh
zvm_define_command <Name> <function>
```

The function runs on the command line being edited: it can change
`BUFFER` and `CURSOR`, and show a message with `zle -M`. It gets:

- `$@`: the arguments, split as the shell does (`:Name a "b c"` gives `a`
  and `b c`)
- `ZVM_EX_ARGS`: the arguments as typed
- `ZVM_EX_LINE1`, `ZVM_EX_LINE2`: the range, as line numbers from 1; the
  current line when none is given
- `ZVM_EX_RANGED`: `1` when a range was given
- `ZVM_EX_BANG`: `true` for `:Name!`, else `false`

A range works as for the built-in commands (`:2,3Name`, `:%Name`, and
`:'<,'>Name` from visual mode). `:command` lists your commands, and
`:command Up` those starting with `Up`.

For example, `:Upper` uppercases the current line, or the lines of a
range:

```zsh
function upper_lines() {
  local -a lines=("${(@f)BUFFER}")
  local -i i
  for (( i = ZVM_EX_LINE1; i <= ZVM_EX_LINE2; i++ )); do
    lines[i]=${(U)lines[i]}
  done
  BUFFER=${(F)lines}
}
zvm_define_command Upper upper_lines
```

<!-- #endregion custom-commands -->

Slow commands in the background
--------
<!-- #region async -->

A widget or command calling a slow program (an AI tool, a network
request, a big `git` command) would freeze typing until it ends.
`zvm_async` runs it in the background instead, and calls you back:

```zsh
zvm_async [-n <name>] <callback> <command> [args...]
```

The command (a program, or a function of yours) runs with no input and
its errors discarded. When it ends, the callback function runs like a
widget, with the command's output in `REPLY` and its exit status as `$1`:
it can change `BUFFER` and `CURSOR` (one `u` undoes it) or show a message
with `zle -M`. You can go on typing meanwhile.

One job of each name runs at a time: starting another one with the same
name cancels it, and so does `zvm_async_cancel [name]`. Leaving the line
(Enter, `Ctrl-C`) cancels every job. Jobs started without `-n` all count
as one name, so an extension should name its jobs (e.g. after itself):
then other extensions' jobs don't cancel them. A cancelled job's callback
never runs, and its command is stopped.

For example, `gA` in normal mode asks an AI tool to fix the command line
(any command reading a prompt on its input works: `llm`, `ollama run
llama3`, `claude -p`...). The answer replaces the line for you to check:
never run what a tool returns without reading it.

```zsh
function ai_fix() {
  zle -M "Asking the AI..."
  zvm_async -n ai_fix ai_fix_done ai_fix_ask "$BUFFER"
}
function ai_fix_ask() {
  print -r -- "Fix this zsh command. Answer with the command only: $1" | llm
}
function ai_fix_done() {
  if (( $1 )); then
    zle -M "The AI failed (status $1)"
    return
  fi
  BUFFER=$REPLY
  CURSOR=$#BUFFER
  zle -M ""
}
zvm_define_widget ai_fix
zvm_bindkey vicmd gA ai_fix
```

<!-- #endregion async -->

Packs
--------
<!-- #region packs -->

zsh-vi-mode comes with a few packs: extensions that are part of it and
tested with it, as Vim's optional packages are, but loaded only when you
turn them on. Name them in `ZVM_PACKS`, in your `.zshrc` (before or after
the plugin is loaded) or in `zvm_config`:

```zsh
ZVM_PACKS=(argument exchange calc)
```

| Pack | What it adds |
| --- | --- |
| `argument` | `ia`/`aa` text objects for the arguments of a command, quotes and all (`cia`, `daa`) |
| `exchange` | `cx{motion}` twice swaps two pieces of text |
| `replace` | `gr{motion}` replaces text with a register |
| `calc` | a calculator: `= 2*(3+4)` + Enter, the expression register (`"=2*21<CR>p`, `Ctrl-R =` on the `:` line), `g={motion}` replaces arithmetic with its value |
| `case` | `crs`, `crc`, `crk`, `cru` convert names to snake_case, camelCase, kebab-case, UPPER_CASE |
| `jump` | `Ctrl-O`/`Ctrl-I` back and forward through directories, `gf` on a directory, `:cd {keywords}` to the best one you have been to (often and lately), with pick lists; optional `z`/`zi` commands with completion, and an import of your history |
| `label` | `\s` and two characters jump anywhere on the line, through a label when there are several |
| `sort` | `gs{motion}` sorts words, a list's items or lines; `gss` the line |
| `split` | `gS` splits a long command into lines (after `\|`, `&&`, `\|\|`, `;`, or before each option with ` \`), and joins it back |
| `subword` | `\w`, `\b`, `\e` move by the parts of a name (`myApiKey`, `user_id`, `--dry-run`); `i\w` and `a\w` select one |
| `switch` | `Ctrl-A`/`Ctrl-X` also switch words: `true` → `false`, `&&` → `\|\|`, `Monday` → `Tuesday`, `Jan` → `Feb`, `GET` → `POST`, `dev` → `staging`; dates and versions: `2026-12-31` → `2027-01-01`, `v1.2.3` → `v1.3.0` |

A pack added in a running shell (`ZVM_PACKS+=(case)`) loads at the next
prompt. To leave one out for a while, put it in `ZVM_DISABLED_EXTENSIONS`.
The packs are in the `packs` directory next to `zsh-vi-mode.zsh`; a
package that installs only the two `.zsh` files has none, and zsh-vi-mode
says so.

<!-- #endregion packs -->

Extensions
--------
<!-- #region extensions -->

An extension is a Zsh plugin that adds widgets, keys and `:` commands to
zsh-vi-mode. zsh-vi-mode loads extensions; installing and updating them
is up to you. Either:

- install it as any plugin, with your plugin manager, or `source` it in
  your `.zshrc` (before or after zsh-vi-mode), or
- put it in the extensions directory,
  `~/.config/zsh-vi-mode/extensions` (or `$XDG_CONFIG_HOME/zsh-vi-mode/extensions`,
  or `ZVM_EXTENSIONS_DIR`), which zsh-vi-mode loads when it starts:

  ```zsh
  # A community extension, from git (update it with git pull)
  git clone https://github.com/someone/zvm-ext ~/.config/zsh-vi-mode/extensions/zvm-ext

  # Or a file of your own
  $EDITOR ~/.config/zsh-vi-mode/extensions/mine.zsh
  ```

  It loads each `*.zsh` file there, and each directory's `*.plugin.zsh`,
  in name order. A name starting with `_` is skipped, to park one. A file
  of your own can simply define its widgets, keys and commands (use
  `typeset -g` for its variables): it is registered under its name.

Writing one: do the work in a setup function, and add the extension to
`ZVM_EXTENSIONS` as `"name version setup-function [min-zsh-vi-mode-version]"`:

```zsh
# my-ext.plugin.zsh
function my_ext_upper() { BUFFER=${(U)BUFFER} }

function my_ext_setup() {
  zvm_define_widget my_ext_upper
  zvm_bindkey vicmd gA my_ext_upper   # (normal mode keys bind lazily)
  zvm_define_command Upper my_ext_upper
}

ZVM_EXTENSIONS+=('my-ext 1.0.0 my_ext_setup 0.14.0')
```

For complete ones to start from, see the
[example extensions](https://github.com/jeffreytse/zsh-vi-mode/tree/master/examples)
(also on the website, with what each one shows): an AI fixing your
command line (`ai`), a warning about risky commands as you type them
(`danger`), `sudo` before the line (`sudo`), and keeping a command's
output in a register (`capture`). The [packs](https://github.com/jeffreytse/zsh-vi-mode/tree/master/packs)
are complete extensions too.

zsh-vi-mode sets up the extensions once it has started, in the order they
were added, over its own keys and under yours (a key you bind in your
`.zshrc` or hooks wins). An extension added later is set up at the next
prompt. Then:

- An extension whose setup fails (an error or a non-zero status) is
  reported, and the others still load. The same goes for a file of the
  extensions directory (its last command must succeed).
- An extension needing a newer zsh-vi-mode isn't loaded, with a message.
- An extension taking a key or command another extension (or you)
  defined gets a warning; `ZVM_QUIET_CONFLICTS=true` turns it off.
- `ZVM_EXTENSION_STATUS` holds each one's status, `ZVM_EXTENSION_TIMES`
  the milliseconds it took to set up (or a file of the extensions
  directory to load), and `zvm_system_report` lists them with both, to
  find one slowing the shell's start:

  ```
  - Extensions:
    - my-ext 1.0.0: ok, 2 definitions, 3.2ms (~/my-ext/my-ext.plugin.zsh)
  ```

To find out what a key or command runs, and which extension or file
defined it (and what it replaced):

```zsh
zvm_whence vicmd gA     # a key, in a keymap
zvm_whence :Upper       # a : command
```

or, in normal mode, `:verbose gA` and `:verbose :Upper`.

To see what each key you type runs, turn on the key trace, then read the
log (each line has the time, the shell's PID, the mode, the keymap, the
keys, the widget and who defined it, and, for keys zsh-vi-mode reads
itself, the time they took):

```zsh
ZVM_DEBUG=true                       # ZVM_DEBUG_FILE=... for another file
tail -f ${TMPDIR:-/tmp}/zvm-debug.log
```

An extension can write to it too, with `zvm_debug_log <message>` (only
while `ZVM_DEBUG` is on), and the time each extension took to set up is
logged.

To find an extension causing a problem, turn them off: all of them first,
then half of them, and so on:

```zsh
ZVM_DISABLED_EXTENSIONS=(all)        # in your .zshrc, before zsh-vi-mode starts
ZVM_DISABLED_EXTENSIONS=(my-ext)     # or some, by name
```

<!-- #endregion extensions -->

Keyword switch handlers
--------
<!-- #region keyword-switch-handlers -->

`Ctrl-A` and `Ctrl-X` in normal mode switch the keyword under the cursor,
or else add to the number at or after it. Each kind of keyword is a
handler in the `zvm_switch_keyword_handlers` array, tried in order (the
[`switch` pack](#packs) adds booleans, operators, weekdays, months and
more). Add your own:

```zsh
# A handler gets the word under the cursor and "true" (Ctrl-A) or
# "false" (Ctrl-X). When it handles the word, it prints the replacement
# (no spaces), then where the replaced part starts and ends in the word.
function my_switch_env() {
  local word=$1 increase=$2
  local -a envs=(dev staging prod)
  local -i i=${envs[(Ie)$word]}
  (( i )) || return
  if $increase; then (( i = i % 3 + 1 )); else (( i = (i + 1) % 3 + 1 )); fi
  print -r -- $envs[i] 0 $#word
}
zvm_switch_keyword_handlers+=(my_switch_env)
```

With it, `Ctrl-A` on `deploy --to dev` gives `deploy --to staging`.

A handler of more than a word (a date, a version) finds it in `BUFFER`
around `CURSOR`: the word starts at `ZVM_SWITCH_START`, and the places it
prints are from there. A fourth one, when printed, is where the cursor
goes in the replacement (else on its last character), so that a count
goes on with the same part.

<!-- #endregion keyword-switch-handlers -->

Public API
--------
<!-- #region public-api -->

These are the functions, variables and hooks extensions and your
configuration can rely on. They follow [Semantic Versioning](https://semver.org):
they only change in a breaking way in a major release, and something
going away is deprecated, with a warning, for at least one minor release
first. Anything else (other `zvm_*` functions and `ZVM_*` variables) is
internal and may change in any release. The tests check each of them.

Functions:

| Function | Use |
| --- | --- |
| `zvm_define_widget <widget> [function]` | define a widget (wrapping an existing one of the same name) |
| `zvm_bindkey <keymap> <keys> <widget> [args]` | bind keys in `viins`, `vicmd`, `visual` or `viopp` |
| `zvm_define_command <Name> <function>` | add a `:` command |
| `zvm_define_operator <keys> <function>` | add an operator, as Vim's `operatorfunc` and `g@` |
| `zvm_repeatable [keys]` | let `.` repeat the widget running now |
| `zvm_register_get <name>`, `zvm_register_set <name> <text> [char\|line]`, `zvm_register_name`, `zvm_register_expression` | read and write registers, the one named for the key running now, and read an expression for `=` |
| `zvm_async [-n <name>] <callback> <command> [args...]`, `zvm_async_cancel [name]` | run a command in the background |
| `zvm_cd <directory>` | change the directory from a widget: the prompt shows it, the line stays |
| `zvm_whence <keymap> <keys>`, `zvm_whence :<Name>` | show what a key or command runs, and who defined it |
| `zvm_debug_log <message>` | write to the debug log, when `ZVM_DEBUG` is on |
| `zvm_select_vi_mode <mode> [reset-prompt]` | switch the vi mode (one of the `ZVM_MODE_*` values) |
| `zvm_version`, `zvm_system_report` | show the version, and the report for an issue |

Variables:

| Variable | Use |
| --- | --- |
| `ZVM_MODE` | the current vi mode: `ZVM_MODE_NORMAL`, `ZVM_MODE_INSERT`, `ZVM_MODE_VISUAL`, `ZVM_MODE_VISUAL_LINE`, `ZVM_MODE_VISUAL_BLOCK` or `ZVM_MODE_REPLACE` |
| `ZVM_VERSION` | the version of zsh-vi-mode |
| `ZVM_EXTENSIONS`, `ZVM_EXTENSION_STATUS`, `ZVM_EXTENSION_TIMES` | the extensions (`"name version setup [min-version]"`), their status, and the milliseconds each took to set up |
| `ZVM_DISABLED_EXTENSIONS`, `ZVM_EXTENSIONS_DIR`, `ZVM_QUIET_CONFLICTS` | which extensions load, from where, and conflict warnings |
| `ZVM_DEBUG`, `ZVM_DEBUG_FILE` | the key trace |
| `zvm_switch_keyword_handlers` | the `Ctrl-A`/`Ctrl-X` handlers |
| `ZVM_EXPRESSION_FUNC`, `ZVM_CD_FUNC` | the functions an extension gives for the `=` register and for `:cd` |
| the options documented in [Configuration](#configuration-function) | settings |

Hooks, each a function you define or an array of commands:

| Function | Array | Runs |
| --- | --- | --- |
| `zvm_before_init`, `zvm_after_init` | `zvm_before_init_commands`, `zvm_after_init_commands` | when zsh-vi-mode starts |
| `zvm_before_lazy_keybindings`, `zvm_after_lazy_keybindings` | `zvm_before_lazy_keybindings_commands`, `zvm_after_lazy_keybindings_commands` | around the normal mode keybindings, the first time normal mode is entered |
| `zvm_before_select_vi_mode`, `zvm_after_select_vi_mode` | `zvm_before_select_vi_mode_commands`, `zvm_after_select_vi_mode_commands` | around each change of vi mode |
| `zvm_line_init` | `zvm_line_init_commands` | when a new line starts (in its first mode) |
| `zvm_line_change` | `zvm_line_change_commands` | when the text of the line has changed, before it is drawn (not again for what the hook itself changes) |
| `zvm_line_finish` | `zvm_line_finish_commands` | when the line is accepted (not on `Ctrl-C`) |

The line hooks run in zle, so they can read and change `BUFFER` and
`CURSOR`. For example, to show how long the line
is as you type:

```zsh
function zvm_line_change() {
  zle -M "$#BUFFER characters"
}
```

<!-- #endregion public-api -->

Vi Mode Indicator
--------
<!-- #region vi-mode-indicator -->

This plugin has provided a `ZVM_MODE` variable for you to retrieve
current vi mode and better show the indicator.

And currently the below modes are supported:

```zsh
ZVM_MODE_NORMAL
ZVM_MODE_INSERT
ZVM_MODE_VISUAL
ZVM_MODE_VISUAL_LINE
ZVM_MODE_VISUAL_BLOCK
ZVM_MODE_REPLACE
```

For updating the vi mode indicator, we should add our commands to 
`zvm_after_select_vi_mode_commands`. For example:

```zsh
# The plugin will auto execute this zvm_after_select_vi_mode function
function zvm_after_select_vi_mode() {
  case $ZVM_MODE in
    $ZVM_MODE_NORMAL)
      # Something you want to do...
    ;;
    $ZVM_MODE_INSERT)
      # Something you want to do...
    ;;
    $ZVM_MODE_VISUAL)
      # Something you want to do...
    ;;
    $ZVM_MODE_VISUAL_LINE)
      # Something you want to do...
    ;;
    $ZVM_MODE_VISUAL_BLOCK)
      # Something you want to do...
    ;;
    $ZVM_MODE_REPLACE)
      # Something you want to do...
    ;;
  esac
}
```

For example, to show the mode in the prompt, which helps when the
terminal doesn't change the cursor shape (e.g. PuTTY), set a variable
from the hook and show it in `PROMPT` or `RPROMPT`. The prompt is
redrawn on each mode change:

```zsh
setopt prompt_subst
RPROMPT='${VI_MODE_INDICATOR}'

function zvm_after_select_vi_mode() {
  case $ZVM_MODE in
    $ZVM_MODE_NORMAL) VI_MODE_INDICATOR='%F{green}NORMAL%f';;
    $ZVM_MODE_INSERT) VI_MODE_INDICATOR='%F{blue}INSERT%f';;
    $ZVM_MODE_VISUAL) VI_MODE_INDICATOR='%F{yellow}VISUAL%f';;
    $ZVM_MODE_VISUAL_LINE) VI_MODE_INDICATOR='%F{yellow}V-LINE%f';;
    $ZVM_MODE_VISUAL_BLOCK) VI_MODE_INDICATOR='%F{yellow}V-BLOCK%f';;
    $ZVM_MODE_REPLACE) VI_MODE_INDICATOR='%F{red}REPLACE%f';;
  esac
}
```

With a theme or prompt framework that sets `RPROMPT` itself (e.g. an
Oh My Zsh theme), add the indicator to its prompt after it is loaded,
e.g. `RPROMPT='${VI_MODE_INDICATOR} '$RPROMPT`.

#### Starship

[Starship](https://starship.rs) tells insert and normal mode apart
by itself (its `success_symbol` and `vimcmd_symbol`), but in zsh it
has no way to tell visual or replace mode from normal mode. To show
a symbol for each mode, export the mode for Starship from a hook,
after zsh-vi-mode is loaded:

```zsh
# Tell starship the zsh-vi-mode mode
function zvm_starship_mode() {
  unset STARSHIP_VI_NORMAL STARSHIP_VI_VISUAL STARSHIP_VI_REPLACE
  case $ZVM_MODE in
    $ZVM_MODE_NORMAL) export STARSHIP_VI_NORMAL=1;;
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK)
      export STARSHIP_VI_VISUAL=1;;
    $ZVM_MODE_REPLACE) export STARSHIP_VI_REPLACE=1;;
  esac
}
zvm_after_select_vi_mode_commands+=(zvm_starship_mode)
```

and show it with `env_var` modules in `~/.config/starship.toml`,
letting the `character` module draw only the insert mode symbol:

```toml
format = "$all${env_var.STARSHIP_VI_NORMAL}${env_var.STARSHIP_VI_VISUAL}${env_var.STARSHIP_VI_REPLACE}$character"

[character]
format = "$symbol"
success_symbol = "[❯](bold green) "
error_symbol = "[❯](bold red) "
vimcmd_symbol = ""

[env_var.STARSHIP_VI_NORMAL]
format = "[❮](bold green) "
[env_var.STARSHIP_VI_VISUAL]
format = "[❮](bold yellow) "
[env_var.STARSHIP_VI_REPLACE]
format = "[❮](bold purple) "
```

<!-- #endregion vi-mode-indicator -->

Custom Cursor Style
--------
<!-- #region custom-cursor-style -->

This plugin has provided some options for users to custom the cursor
style for better terminal compatibility.

- You can disable this feature by the `ZVM_CURSOR_STYLE_ENABLED`
  option (Default is `true`)

```zsh
# Disable the cursor style feature
ZVM_CURSOR_STYLE_ENABLED=false
```

- You can set your cursor style for different vi mode:

```zsh
# The prompt cursor in normal mode
ZVM_NORMAL_MODE_CURSOR

# The prompt cursor in insert mode
ZVM_INSERT_MODE_CURSOR

# The prompt cursor in visual mode
ZVM_VISUAL_MODE_CURSOR

# The prompt cursor in visual line mode
ZVM_VISUAL_LINE_MODE_CURSOR

# The prompt cursor in visual block mode
ZVM_VISUAL_BLOCK_MODE_CURSOR

# The prompt cursor in operator pending mode
ZVM_OPPEND_MODE_CURSOR
```

- And the below cursor styles are supported:

```zsh
ZVM_CURSOR_USER_DEFAULT
ZVM_CURSOR_BLOCK
ZVM_CURSOR_UNDERLINE
ZVM_CURSOR_BEAM
ZVM_CURSOR_BLINKING_BLOCK
ZVM_CURSOR_BLINKING_UNDERLINE
ZVM_CURSOR_BLINKING_BEAM
```

- Custom your cursor style is easy as below, in `zvm_config` (or after
  sourcing the plugin): the plugin defines the `ZVM_CURSOR_*` styles, so
  before it is sourced `$ZVM_CURSOR_BLINKING_BEAM` is still empty, and the
  default style is used instead.

```zsh
# The plugin will auto execute this zvm_config function
function zvm_config() {
  ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BEAM
  ZVM_NORMAL_MODE_CURSOR=$ZVM_CURSOR_BLOCK
  ZVM_OPPEND_MODE_CURSOR=$ZVM_CURSOR_UNDERLINE
}
```

- Also, custom your colorful cursor style as below (after setting the
  styles, in the same `zvm_config`):

```zsh
# The plugin will auto execute this zvm_config function
zvm_config() {
  # Retrieve the cursor styles
  local ncur=$(zvm_cursor_style $ZVM_NORMAL_MODE_CURSOR)
  local icur=$(zvm_cursor_style $ZVM_INSERT_MODE_CURSOR)

  # Append your custom color for your cursor
  ZVM_INSERT_MODE_CURSOR=$icur'\e]12;red\a'
  ZVM_NORMAL_MODE_CURSOR=$ncur'\e]12;#008800\a'
}
```

We can use `ZVM_TERM` option to set the term type for plugin to handle
terminal escape sequences, default is `$TERM`. It could be `xterm-256color`,
`alacritty-256color`, `st-256color`, etc. It's important for some
terminal emulators to show cursor properly.

<!-- #endregion custom-cursor-style -->

Highlight Behavior
--------
<!-- #region highlight-behavior -->

You can use `ZVM_VI_HIGHLIGHT_BACKGROUND`, `ZVM_VI_HIGHLIGHT_FOREGROUND`
and `ZVM_VI_HIGHLIGHT_EXTRASTYLE` to change the highlight behaviors (
surrounds, visual-line, etc.), the color value could be _a color name_ or
_a hex color value_.

By default the highlight is a neutral gray background (`#4e4e4e`) with
no text color of its own, so the text keeps its colors, including those
of a syntax highlighting plugin. An empty `ZVM_VI_HIGHLIGHT_FOREGROUND`
(the default) means exactly that.

For example:

```zsh
ZVM_VI_HIGHLIGHT_FOREGROUND=green             # Color name
ZVM_VI_HIGHLIGHT_FOREGROUND=#008800           # Hex value
ZVM_VI_HIGHLIGHT_BACKGROUND=red               # Color name
ZVM_VI_HIGHLIGHT_BACKGROUND=#ff0000           # Hex value
ZVM_VI_HIGHLIGHT_EXTRASTYLE=bold,underline    # bold and underline
ZVM_VI_HIGHLIGHT_BACKGROUND=#d0d0d0           # For a light terminal theme
```

To bring back the white-on-red highlight of versions before 0.14.0:

```zsh
ZVM_VI_HIGHLIGHT_FOREGROUND=#eeeeee
ZVM_VI_HIGHLIGHT_BACKGROUND=#cc0000
```

The visual selection style is also applied as the `region` style of
`zle_highlight`, so highlighting plugins that redraw the selection
themselves (e.g. [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
and [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting))
show it in the same style, regardless of the order the plugins are
loaded in. If you set a `region` style in `zle_highlight` yourself, it
is left untouched and used for the selection instead.

To turn zsh-vi-mode's highlighting off (the selection, the text put and
the surrounds being changed), and leave the selection to zle and your
highlighting plugin, in their own `region` style:

```zsh
ZVM_VI_HIGHLIGHT_ENABLED=false
```

To briefly highlight the text you yank (`yiw`, `yy`, `y` in visual mode,
...), as Neovim's `vim.hl.on_yank()` does, set how long it stays, in
seconds (default `0`, off). The highlight also goes at your next change,
and it uses the highlight colours above:

```zsh
ZVM_VI_HIGHLIGHT_YANK_DURATION=0.2
```

<!-- #endregion highlight-behavior -->

Command Line Initial Mode
--------
<!-- #region command-line-initial-mode -->

You can set the command line initial mode by the `ZVM_LINE_INIT_MODE`
option.

Currently the below modes are supported:

- `ZVM_MODE_LAST`   : Starting with last mode (Default).
- `ZVM_MODE_INSERT` : Starting with insert mode.
- `ZVM_MODE_NORMAL` : Starting with normal mode.

For example:

```zsh
# Always starting with insert mode for each command line
ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
```

<!-- #endregion command-line-initial-mode -->

Lazy Keybindings
--------
<!-- #region lazy-keybindings -->

This plugin has supported the lazy keybindings feature, and it is enabled
by default. To disable it, you can set the option `ZVM_LAZY_KEYBINDINGS`
to `false` before this plugin is loaded. This feature will postpone all
the keybindings of `normal` and `visual` mode to the first time you enter
the normal mode.

It can greatly improve the startup speed, especially you open the terminal
and just want to execute a simple command.

<!-- #endregion lazy-keybindings -->

Compiled Loading
--------
<!-- #region compiled-loading -->

Most of the time loading this plugin takes goes to Zsh reading its code.
So once it has started, the plugin compiles itself into Zsh's wordcode,
`zsh-vi-mode.zsh.zwc` next to `zsh-vi-mode.zsh`, in the background. Each
new shell then reads the compiled file instead, and loads the plugin
several times faster (about 11 ms to 2 ms).

It is compiled again after each update (when `zsh-vi-mode.zsh` is newer
than the `.zwc`), and only where the plugin's directory is writable. A
plugin manager that compiles plugins itself (as zinit does) leaves
nothing to do. To turn it off:

```zsh
ZVM_AUTO_COMPILE=false
```

To compile it yourself instead, after each update:

```zsh
zcompile -U ~/path/to/zsh-vi-mode/zsh-vi-mode.zsh
```

<!-- #endregion compiled-loading -->

Initialization Mode
--------
<!-- #region initialization-mode -->

In order to prevent various problems related to keybindings caused by the
plugin sourcing sequence, and also keep the same functionality for this
plugin, the initialization of this plugin was postponed to the first
command line starting.

However, almost all plugins are initialized when the script is sourced.
Therefore, this plugin provides an option `ZVM_INIT_MODE` to change the
initialization mode.

For example:

```zsh
# Do the initialization when the script is sourced (i.e. Initialize instantly)
ZVM_INIT_MODE=sourcing
```

<!-- #endregion initialization-mode -->

## 🆚 Comparison
<!-- #region comparison -->

ZVM was written to fix the rough edges of Zsh's own vi mode
(`bindkey -v`), so that is the main comparison. Other vi-mode plugins are
covered at the end.

### Zsh's built-in vi mode

Zsh's vi mode already has insert, command, operator-pending, visual,
visual line and replace modes, with words, lines, marks, registers,
search, counts and `.`. ZVM keeps all of that and adds the Vim behaviour
that Zsh's widgets don't provide:

| | Zsh's vi mode | ZVM |
| --- | --- | --- |
| Text objects | `iw`, `aw`, `iW`, `aW`, `ia`, `aa` | words, quotes, brackets, tags and paragraphs, with counts |
| Surrounds | none | add, change, delete and select (vim-surround style) |
| `Ctrl-A` / `Ctrl-X` | unbound | increase / decrease numbers, booleans, weekdays, months, operators |
| Repeat | `.` repeats Zsh's own changes | `.` also repeats changes made with ZVM's text objects and `Ctrl-A` / `Ctrl-X` |
| Visual modes | visual and visual line, drawn as Zsh's region | Vim's selection rules, visual block mode (`Ctrl-V`), its own highlight colors (`ZVM_VI_HIGHLIGHT_*`) |
| Operator-pending cursor | unchanged | underline cursor until the motion or text object arrives |
| Cursor per mode | none | block, beam or underline for each mode |
| Mode indicator | `$KEYMAP` and the `zle-keymap-select` hook | `$ZVM_MODE` and the `zvm_*_select_vi_mode_commands` hooks |
| Esc delay | waits `KEYTIMEOUT` (0.4s) | the NEX engine leaves insert mode at once; the ZLE engine waits like Zsh |
| Custom escape keys | `bindkey -M viins jk vi-cmd-mode`, waiting `KEYTIMEOUT` after each `j` | `jj`, `jk`, ... separately for insert, visual and operator-pending modes |
| Command line (`:`) | runs a widget by name (`execute-named-cmd`) | `:w`, `:r`, `:s`, `:{N}`, ranges, and widgets by name |
| Clipboard | ZLE's kill buffer | optional system clipboard integration |
| Configuration | `bindkey` | `zvm_define_widget`, `zvm_bindkey`, the `zvm_*_commands` hooks and the `ZVM_*` options |

### Other vi-mode plugins

Most vi-mode plugins are a layer on top of Zsh's vi mode, so they inherit
its key handling:

- [oh-my-zsh's vi-mode](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/vi-mode):
  mode indicators, cursor styles, system clipboard sync and a few extra
  bindings.
- [Nyquase/vi-mode](https://github.com/Nyquase/vi-mode): a mode indicator
  and cursor shapes, often used together with zsh-vimode-visual.
- [zsh-vimode-visual](https://github.com/babarot/zsh-vimode-visual): adds a
  visual mode keymap to Zsh's vi mode.
- [sharat87/zsh-vim-mode](https://github.com/sharat87/zsh-vim-mode): a small
  set of extra bindings and a mode indicator.
- [softmoth/zsh-vim-mode](https://github.com/softmoth/zsh-vim-mode): binds
  Zsh's own surround widgets (`cs`, `ds`, `ys`) and text objects, Emacs keys
  in insert mode, a cursor color and shape and a prompt indicator per mode,
  and `$VIM_MODE_KEYMAP`. As it keeps Zsh's key handling, `Esc` waits
  `KEYTIMEOUT` when a binding starts with `Esc`.

ZVM instead implements the key handling itself, on ZLE or on its own NEX
engine, which is what lets it follow Vim beyond what Zsh's widgets do. Its
test suite checks that behaviour against Neovim.

<!-- #endregion comparison -->

## 💎 Credits
<!-- #region credits -->

- [Zsh](https://www.zsh.org/) - A powerful shell that operates as both an interactive shell and as a scripting language interpreter.
- [Oh-My-Zsh](https://github.com/ohmyzsh/ohmyzsh) - A delightful, open source, community-driven framework for managing your ZSH configuration.
- [vim-surround](https://github.com/tpope/vim-surround) - A vim plugin all about "surroundings": parentheses, brackets, quotes, XML tags, and more.
- [vim-sandwich](https://github.com/machakann/vim-sandwich) - A set of operator and textobject plugins to add/delete/replace surroundings of a sandwiched textobject.

<!-- #endregion credits -->

## 🔫 Contributing

Issues and Pull Requests are greatly appreciated. If you've never contributed to an open source project before I'm more than happy to walk you through how to create a pull request.

You can start by [opening an issue](https://github.com/jeffreytse/zsh-vi-mode/issues/new) describing the problem that you're looking to resolve and we'll go from there.

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to work on the plugin, and please follow our [Code of Conduct](CODE_OF_CONDUCT.md). Please run the tests before sending a change:

```sh
make test
```

This runs the unit tests, real Zsh sessions on both readkey engines, the Vim
behaviour cases (checked against Neovim), checks with other plugins
(zsh-syntax-highlighting, zsh-autosuggestions) and, when tmux or GNU screen
is installed, terminal tests. `make perf` checks loading time and key handling
against timing budgets. See [tests/README.md](tests/README.md) for running
a subset, adding cases and regenerating the Neovim fixtures.

## 🌈 License
<!-- #region license -->

This plugin is licensed under the [MIT license](https://opensource.org/licenses/mit-license.php) © Jeffrey Tse.
<!-- #endregion license -->
