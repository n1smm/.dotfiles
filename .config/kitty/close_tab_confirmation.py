#!/usr/bin/env python3
from kitty.boss import Boss


def main(_args: list[str]) -> str:
    answer = input("kill curent window (y/n)?: ")
    answer = answer.strip().lower()
    return answer

def handle_result(args: list[str], answer: str, target_window_id: int, boss: Boss) -> None:
    window = boss.window_id_map.get(target_window_id)
    if window is None:
        return

    if answer == "y":
        print("closing window:", window)
        window.close()
        # boss.call_remote_control(window, ("close-window", True))
        


    


