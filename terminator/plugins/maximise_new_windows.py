"""Make window_state = maximise (or fullscreen) apply to every window, not only the first.

Windows opened later (Ctrl+Alt+T while Terminator is already running) are created over DBus
by the running instance: Terminator calls maximize() on them, but they come up normal size.
Asking again once the window is on screen works.

The very first window of a Terminator process needs it too (after boot it can come up normal
size as well), but Terminator imports this folder only when it makes the first terminal, after
that window exists: so the windows already there are hooked when this file is imported.

Not a real plugin, like no_ibus.py: Terminator imports every file in this folder before the
first window is shown, and that is enough to patch the Window class.
"""
from gi.repository import GLib
from terminatorlib.terminator import Terminator
from terminatorlib.window import Window

AVAILABLE = []

_apply_config = Window.apply_config


def _reapply_state(window, _event):
    state = window.config['window_state']
    if state == 'maximise':
        GLib.idle_add(window.maximize)
    elif state == 'fullscreen':
        GLib.idle_add(window.fullscreen)
    window.disconnect(window._reapply_state_id)
    return False


def _watch(window):
    if not getattr(window, '_reapply_state_id', None):
        window._reapply_state_id = window.connect('map-event', _reapply_state)


def apply_config(self):
    _apply_config(self)
    _watch(self)


Window.apply_config = apply_config
for _window in Terminator().windows:
    if not _window.get_mapped():
        _watch(_window)
