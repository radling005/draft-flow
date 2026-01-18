#!/usr/bin/env python3
"""
Hotkey to focus VS Code window.

Usage:
    poetry run python .claude/hotkey.py

Runs in background. Press Ctrl+Alt+C to focus VS Code.
Press Ctrl+C in this terminal to stop.
"""

import ctypes
import ctypes.wintypes
import keyboard

# Win32 API
user32 = ctypes.windll.user32
EnumWindows = user32.EnumWindows
EnumWindowsProc = ctypes.WINFUNCTYPE(ctypes.c_bool, ctypes.wintypes.HWND, ctypes.wintypes.LPARAM)
GetWindowTextW = user32.GetWindowTextW
GetWindowTextLengthW = user32.GetWindowTextLengthW
SetForegroundWindow = user32.SetForegroundWindow
ShowWindow = user32.ShowWindow
IsIconic = user32.IsIconic
BringWindowToTop = user32.BringWindowToTop
keybd_event = user32.keybd_event

SW_RESTORE = 9
SW_SHOW = 5
ALT_KEY = 0x12
KEYEVENTF_EXTENDEDKEY = 0x0001
KEYEVENTF_KEYUP = 0x0002


def get_window_text(hwnd):
    length = GetWindowTextLengthW(hwnd)
    if length > 0:
        buff = ctypes.create_unicode_buffer(length + 1)
        GetWindowTextW(hwnd, buff, length + 1)
        return buff.value
    return ""


def find_and_focus_window(title_contains):
    """Find window containing title and focus it."""
    found_hwnd = None

    def enum_callback(hwnd, lparam):
        nonlocal found_hwnd
        title = get_window_text(hwnd)
        if title_contains.lower() in title.lower():
            found_hwnd = hwnd
            return False  # Stop enumeration
        return True

    EnumWindows(EnumWindowsProc(enum_callback), 0)

    if found_hwnd:
        # Restore if minimized
        if IsIconic(found_hwnd):
            ShowWindow(found_hwnd, SW_RESTORE)

        # Alt key trick to bypass Windows focus stealing prevention
        keybd_event(ALT_KEY, 0, KEYEVENTF_EXTENDEDKEY, 0)
        keybd_event(ALT_KEY, 0, KEYEVENTF_EXTENDEDKEY | KEYEVENTF_KEYUP, 0)

        # Multiple attempts to force focus
        SetForegroundWindow(found_hwnd)
        BringWindowToTop(found_hwnd)
        ShowWindow(found_hwnd, SW_SHOW)
        SetForegroundWindow(found_hwnd)
        return True
    return False


def focus_vscode():
    """Focus VS Code window."""
    if find_and_focus_window("Visual Studio Code"):
        print("Focused VS Code")
    elif find_and_focus_window("Code"):
        print("Focused Code")
    else:
        print("VS Code window not found")


def main():
    hotkey = "ctrl+alt+c"
    print(f"Hotkey listener running. Press {hotkey} to focus VS Code.")
    print("Press Ctrl+C here to stop.")

    keyboard.add_hotkey(hotkey, focus_vscode)
    keyboard.wait()  # Block forever


if __name__ == "__main__":
    main()
