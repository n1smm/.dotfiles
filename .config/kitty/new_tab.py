#!/usr/bin/env python3

### on ubuntu run apt install python3-prompt-toolkit 
### (or istall it with pip globally or for the user)

from prompt_toolkit import prompt
from prompt_toolkit.completion import PathCompleter

def main(_args):
    # location_and_maybe_name = input('New tab: ')
    location_and_maybe_name = prompt('New tab: ', completer=PathCompleter())

    return location_and_maybe_name

def handle_result(args, location_and_maybe_name, target_window_id, boss):
    num_windows = int(args[1])
    pieces = location_and_maybe_name.split(':')
    location = pieces[0]

    if len(pieces) > 1:
        title = pieces[1]
    elif "/" in location:
        title = "tab"
    else:
        title = location

    window = boss.window_id_map.get(target_window_id)

    if window is not None:
        boss.call_remote_control(window, ('launch', '--type=tab', '--cwd=current'))
        boss.call_remote_control(window, ('action', 'set_tab_title', title))
        _set_win(boss, window, location, title)

        if num_windows > 1:
            boss.call_remote_control(window, ('launch', '--type=window', '--location=hsplit', '--cwd=current'))
            boss.call_remote_control(window, ('send-text', 'clearall\n'))
            _set_win(boss, window, location, title)

            if num_windows > 2:
                boss.call_remote_control(window, ('launch', '--type=window', '--location=vsplit', '--cwd=current'))
                _set_win(boss, window, location, title)
                boss.call_remote_control(window, ('send-text', 'clearall\n'))
                boss.call_remote_control(window, ('action', 'resize_window narrower 25'))
                boss.call_remote_control(window, ('action', 'previous_window'))

            boss.call_remote_control(window, ('action', 'previous_window'))
            boss.call_remote_control(window, ('action', 'resize_window taller 18'))
            boss.call_remote_control(window, ('send-text', 'nvim .\n')) # `e` is my terminal alias for vim

def _set_win(boss, window, location, title=None):
    if (location and location != title
        and location not in ("py", "python")):
        boss.call_remote_control(window, ('send-text', f'cd {location}\n'))
    if (title in ("py", "python")
        or location in ("py", "python")):
        boss.call_remote_control(window, ('send-text', 'source .venv/bin/activate\n'))
