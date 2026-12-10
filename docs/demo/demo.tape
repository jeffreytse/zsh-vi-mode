# The demo on the website and in the README, recorded with VHS
# (https://github.com/charmbracelet/vhs). From the repository root:
#
#   vhs docs/demo/demo.tape

Output docs/public/media/demo.mp4
Output docs/public/media/demo.webm
Output docs/public/media/demo.gif

Require zsh

Set Shell zsh
Set FontSize 24
Set Width 1120
Set Height 400
Set Padding 28
Set WindowBar Colorful
Set BorderRadius 10
Set Margin 0
Set Theme "Catppuccin Mocha"
Set TypingSpeed 55ms
Set CursorBlink false
Set PlaybackSpeed 1.0

# VHS starts zsh without rc files: load the demo config off camera.
Hide
Type "source docs/demo/.zshrc"
Enter
Sleep 1s
Ctrl+L
Sleep 300ms
Show

# --- 1. Change a word, then the quotes ------------------------------------
Type@20ms `# ciw changes a word, cs"' changes the quotes`
Enter
Sleep 300ms
Type `echo "fix the typo in teh docs"`
Sleep 400ms
Escape
Sleep 700ms
Type "b"
Sleep 300ms
Type "b"
Sleep 700ms
Type "ciw"
Sleep 500ms
Type "the"
Sleep 300ms
Escape
Sleep 700ms
Type `cs"'`
Sleep 1s
Enter
Sleep 1.5s
Ctrl+L

# --- 2. Increment a number ------------------------------------------------
Type@20ms "# ctrl-a increments the next number"
Enter
Sleep 300ms
Type "curl localhost:8080/health"
Sleep 400ms
Escape
Type "0"
Sleep 700ms
Ctrl+A
Sleep 700ms
Ctrl+A
Sleep 1.5s
Ctrl+C
Ctrl+L

# --- 3. Substitute on the line --------------------------------------------
Type@20ms "# : opens a Vim-style command line"
Enter
Sleep 300ms
Type "echo foo bar foo"
Sleep 400ms
Escape
Sleep 600ms
Type ":s/foo/baz/g"
Sleep 800ms
Enter
Sleep 1s
Enter
Sleep 1.5s
Ctrl+L

# --- 4. Select and surround -----------------------------------------------
Type@20ms `# vi" selects inside the quotes, S] surrounds them`
Enter
Sleep 300ms
Type `print "hello world"`
Sleep 400ms
Escape
Type "h"
Sleep 600ms
Type `vi"`
Sleep 1.2s
Type "S]"
Sleep 1s
Enter
Sleep 2.5s
