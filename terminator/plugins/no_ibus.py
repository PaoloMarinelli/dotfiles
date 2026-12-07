"""Keep IBus out of Terminator: with IBus every key reaches the terminal twice, so
broadcasting to a group types each character twice in the other terminals
(https://github.com/gnome-terminator/terminator/issues/504).

Not a real plugin: Terminator imports every file in this folder before the first terminal is
shown, early enough for GTK to pick the plain input method instead. Dead keys and the keyboard
layouts still work; only the IBus extras (emoji picker) are lost, here and in the GTK programs
started from a Terminator shell.
"""
import os

AVAILABLE = []

os.environ['GTK_IM_MODULE'] = 'gtk-im-context-simple'
