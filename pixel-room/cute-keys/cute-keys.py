#!/usr/bin/env python3
"""cute-keys: tells my shell which keys and mouse buttons I press, for showcase mode (~/.local/bin/cute-showcase).

Runs as cute-keys.service (as me, with the "input" group for this program only), and only while showcase mode is on.
It reads the keyboards and mice in /dev/input and writes one line per press to a private socket
(/run/cute-keys/keys.sock, only I can open it). My shell draws the keycaps (overview/KeyCast.qml).
Nothing is ever written to a file, and no one is listening when no one is connected.

Lines:  d NAME / u NAME   a key went down / up (NAME as in evdev, without KEY_: A, ENTER, LEFTMETA...)
        b LEFT|RIGHT|MIDDLE   a mouse button     s UP|DOWN   the wheel
"""
import os, select, socket, sys, time
import evdev
from evdev import ecodes as E

SOCK = "/run/cute-keys/keys.sock"
BUTTONS = {E.BTN_LEFT: "LEFT", E.BTN_RIGHT: "RIGHT", E.BTN_MIDDLE: "MIDDLE"}


def wanted(d):
    keys = d.capabilities().get(E.EV_KEY, [])
    return E.KEY_A in keys or E.BTN_LEFT in keys       # keyboards, mice, touchpads


def scan(devs):
    have = {d.path for d in devs.values()}
    for p in evdev.list_devices():
        if p in have:
            continue
        try:
            d = evdev.InputDevice(p)
            if wanted(d):
                devs[d.fd] = d
            else:
                d.close()
        except OSError:
            pass


def main():
    try:
        os.unlink(SOCK)
    except FileNotFoundError:
        pass
    old = os.umask(0o177)
    srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    srv.bind(SOCK)
    os.umask(old)
    srv.listen(4)
    srv.setblocking(False)
    clients, devs, last_scan = [], {}, 0
    while True:
        if time.time() - last_scan > 3:                # keyboards plugged in later
            scan(devs)
            last_scan = time.time()
        r, _, _ = select.select([srv] + list(devs), [], [], 1)
        out = []
        for fd in r:
            if fd is srv:
                try:
                    c, _ = srv.accept()
                    c.setblocking(False)
                    clients.append(c)
                except OSError:
                    pass
                continue
            d = devs.get(fd)
            try:
                for ev in d.read():
                    if not clients:
                        continue
                    if ev.type == E.EV_KEY and ev.value in (0, 1):
                        if ev.code in BUTTONS:
                            if ev.value:
                                out.append("b " + BUTTONS[ev.code])
                        elif ev.code < 0x100:          # keyboard keys only (no touchpad finger "keys")
                            n = E.KEY.get(ev.code)
                            n = n[0] if isinstance(n, list) else n
                            if n:
                                out.append(("d " if ev.value else "u ") + n[4:])
                    elif ev.type == E.EV_REL and ev.code == E.REL_WHEEL and ev.value:
                        out.append("s " + ("UP" if ev.value > 0 else "DOWN"))
            except OSError:                             # unplugged
                devs.pop(fd, None)
        if out and clients:
            data = ("\n".join(out) + "\n").encode()
            for c in clients[:]:
                try:
                    c.sendall(data)
                except OSError:
                    c.close()
                    clients.remove(c)


if __name__ == "__main__":
    sys.exit(main())
