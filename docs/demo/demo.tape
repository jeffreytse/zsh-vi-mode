# The demo on the website, recorded with VHS
# (https://github.com/charmbracelet/vhs). Don't run vhs on this file
# directly: from the repository root, run
#
#   python3 docs/demo/render.py
#
# which records it, then adds the captions (`#= text`) and the key labels
# (`#> keys`) below at the moments they are written, and writes
# docs/public/media/demo.{mp4,webm,gif}.
#
# Each scene loads its command line off camera with `print -z`, so every
# scene starts on a clean screen. Nothing is ever run.

Output docs/demo/build/raw.mp4

Require zsh

Set Shell zsh
Set FontSize 28
Set Width 1120
Set Height 320
Set Padding 28
Set WindowBar Colorful
Set BorderRadius 10
Set Margin 0
Set Theme "Catppuccin Mocha"
Set TypingSpeed 60ms
Set CursorBlink false

# VHS starts zsh without rc files: load the demo config off camera, in an
# empty directory.
Hide
Type "source docs/demo/.zshrc && cd $(mktemp -d)"
Enter
Sleep 1s

# --- 1. Fix a typo, then rewrite the message ------------------------------
Type `print -z 'git commit -m "fix: hande empty input"'`
Enter
Sleep 300ms
Ctrl+L
Sleep 300ms
# Start in normal mode, on the typo.
Escape
Sleep 200ms
Type "3b"
Sleep 300ms
Show
#= Fix a typo in a word
Sleep 900ms
#> ciw
Type "ciw"
Sleep 400ms
Type@45ms "handle"
#> Esc
Escape
Sleep 1s
#= Rewrite everything inside the quotes
#> ci"
Type `ci"`
Sleep 400ms
Type@45ms "feat(parser): accept empty input"
#> Esc
Escape
Sleep 1.4s

# --- 2. Visual block ------------------------------------------------------
Hide
Ctrl+C
Type `print -z $'mv a.txt backup/\nmv b.txt backup/\nmv c.txt backup/'`
Enter
Sleep 300ms
Ctrl+L
Sleep 300ms
Escape
Sleep 200ms
Type "0"
Sleep 300ms
Show
#= Change three lines at once
Sleep 900ms
#> ctrl-v
Ctrl+V
Sleep 500ms
#> kkl
Type "kkl"
Sleep 700ms
#> c
Type "c"
Sleep 300ms
Type@80ms "cp"
#> Esc
Escape
Sleep 1.8s

# --- 3. Surround ----------------------------------------------------------
Hide
Ctrl+C
Type `print -z 'docker run -e "TOKEN=abc123" my-app:latest'`
Enter
Sleep 300ms
Ctrl+L
Sleep 300ms
Escape
Sleep 200ms
Type `0f"`
Sleep 300ms
Show
#= Change the quotes
Sleep 900ms
#> cs"'
Type `cs"'`
Sleep 1.2s
#= Add quotes around a WORD
Type "$"
Sleep 500ms
#> ysiW"
Type `ysiW"`
Sleep 1.8s

# --- 4. Substitute ----------------------------------------------------------
Hide
Ctrl+C
Type `print -z 'kubectl --context staging -n staging get pods'`
Enter
Sleep 300ms
Ctrl+L
Sleep 300ms
Escape
Sleep 300ms
Show
#= Substitute, like in Vim
Sleep 900ms
#> :s/staging/prod/g
Type@70ms ":s/staging/prod/g"
Sleep 500ms
#> Enter
Enter
Sleep 2.5s
