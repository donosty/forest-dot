#!/usr/bin/env python3
import json
import re
import subprocess
import sys

DEVICE_RE = re.compile(r"^Device\s+([0-9A-F:]{17})\s+(.+)$", re.IGNORECASE)


def run(cmd, timeout=20):
    return subprocess.run(
        cmd,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        check=False,
        timeout=timeout,
    )


def parse_devices(text):
    devices = {}

    for line in text.splitlines():
        match = DEVICE_RE.match(line.strip())
        if not match:
            continue

        address = match.group(1).upper()
        name = match.group(2).strip() or address

        devices[address] = {
            "address": address,
            "name": name,
            "paired": False,
            "connected": False,
        }

    return list(devices.values())


def state():
    r = run(["bluetoothctl", "show"])

    if r.returncode != 0:
        print(json.dumps({
            "ok": False,
            "enabled": False,
            "discovering": False,
            "pairable": False,
            "error": r.stderr.strip() or "Bluetooth controller unavailable",
        }, ensure_ascii=False))
        return 1

    powered = False
    discovering = False
    pairable = False

    for line in r.stdout.splitlines():
        line = line.strip()

        if line.startswith("Powered:"):
            powered = line.split(":", 1)[1].strip().lower() == "yes"
        elif line.startswith("Discovering:"):
            discovering = line.split(":", 1)[1].strip().lower() == "yes"
        elif line.startswith("Pairable:"):
            pairable = line.split(":", 1)[1].strip().lower() == "yes"

    print(json.dumps({
        "ok": True,
        "enabled": powered,
        "discovering": discovering,
        "pairable": pairable,
    }, ensure_ascii=False))

    return 0


def scan():
    """Discover Bluetooth devices and return the BlueZ cache as JSON."""
    import time

    try:
        scan_result = subprocess.run(
            ["bluetoothctl", "--timeout", "10", "scan", "on"],
            text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            check=False, timeout=15,
        )
    except subprocess.TimeoutExpired:
        scan_result = None

    time.sleep(1)

    try:
        devices_result = subprocess.run(
            ["bluetoothctl", "devices"],
            text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            check=False, timeout=8,
        )
    except subprocess.TimeoutExpired:
        print(json.dumps({
            "ok": False, "devices": [], "count": 0,
            "error": "bluetoothctl devices timed out",
        }, ensure_ascii=False))
        return 1

    devices = parse_devices(devices_result.stdout)

    try:
        subprocess.run(
            ["bluetoothctl", "scan", "off"],
            text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            check=False, timeout=8,
        )
    except subprocess.TimeoutExpired:
        pass

    print(json.dumps({
        "ok": devices_result.returncode == 0,
        "devices": devices,
        "count": len(devices),
        "scan_output": scan_result.stdout.strip() if scan_result else "",
        "scan_error": scan_result.stderr.strip() if scan_result else "",
    }, ensure_ascii=False))
    return 0 if devices_result.returncode == 0 else 1

def connect(address):
    r = run(["bluetoothctl", "connect", address], timeout=20)

    message = r.stdout.strip() or r.stderr.strip()

    print(json.dumps({
        "ok": r.returncode == 0,
        "address": address,
        "message": message or (
            "Connected" if r.returncode == 0 else "Connection failed"
        ),
    }, ensure_ascii=False))

    return r.returncode


def pair(address):
    commands = "\n".join([
        "power on",
        "agent on",
        "default-agent",
        f"pair {address}",
        "quit",
    ]) + "\n"

    try:
        r = subprocess.run(
            ["bluetoothctl"],
            input=commands,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
            timeout=30,
        )
    except subprocess.TimeoutExpired:
        print(json.dumps({
            "ok": False,
            "address": address,
            "message": "Bluetooth pairing timed out",
        }, ensure_ascii=False))
        return 1

    print(json.dumps({
        "ok": r.returncode == 0,
        "address": address,
        "message": (r.stdout + "\n" + r.stderr).strip(),
    }, ensure_ascii=False))

    return r.returncode


def main():
    if len(sys.argv) < 2:
        print(
            "Usage: bluetooth.py scan|state|connect ADDRESS|pair ADDRESS",
            file=sys.stderr,
        )
        return 2

    action = sys.argv[1]

    if action == "scan":
        return scan()

    if action == "state":
        return state()

    if action == "connect" and len(sys.argv) >= 3:
        return connect(sys.argv[2])

    if action == "pair" and len(sys.argv) >= 3:
        return pair(sys.argv[2])

    print("Invalid arguments", file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
