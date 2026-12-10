"""Make window_state = maximise (or fullscreen) apply to every window, not only the first.

Windows opened later (Ctrl+Alt+T while Terminator is already running) are created over DBus
by the running instance: Terminator calls maximize() on them, but they come up normal size.
Asking again once the window is on screen works.

Not a real plugin, like no_ibus.py: Terminator imports every file in this folder at startup,
and that is enough to patch the Window class.
"""
from gi.repository import GLib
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


def apply_config(self):
    _apply_config(self)
    if not getattr(self, '_reapply_state_id', None):
        self._reapply_state_id = self.connect('map-event', _reapply_state)


Window.apply_config = apply_config
