#!/usr/bin/env python3
import json, subprocess, sys

def run(cmd):
    r = subprocess.run(cmd, text=True, stdout=subprocess.PIPE,
                       stderr=subprocess.PIPE, check=False)
    return r.returncode, r.stdout, r.stderr

def parse_nmcli(line):
    fields, cur, escaped = [], "", False
    for ch in line:
        if escaped:
            cur += ch
            escaped = False
        elif ch == "\\":
            escaped = True
        elif ch == ":":
            fields.append(cur)
            cur = ""
        else:
            cur += ch
    fields.append(cur)
    return fields

def scan():
    code, out, err = run([
        "nmcli", "-t", "-e", "yes",
        "-f", "IN-USE,SSID,SIGNAL,SECURITY",
        "device", "wifi", "list", "--rescan", "yes"
    ])
    if code:
        print(json.dumps({"ok": False, "networks": [],
                          "error": err.strip() or "Wi-Fi scan failed"},
                         ensure_ascii=False))
        return code

    by_ssid = {}
    for line in out.splitlines():
        if not line.strip():
            continue
        p = parse_nmcli(line)
        if len(p) < 4:
            continue
        active, ssid, signal, security = p[:4]
        ssid = ssid.strip() or "Hidden network"
        signal = int(signal) if signal.strip().isdigit() else 0
        security = security.strip()
        item = {
            "ssid": ssid,
            "signal": signal,
            "security": security,
            "secured": security not in ("", "--"),
            "active": active.strip() == "*"
        }
        old = by_ssid.get(ssid)
        if old is None or item["active"] or signal > old["signal"]:
            by_ssid[ssid] = item

    networks = sorted(by_ssid.values(),
                      key=lambda x: (not x["active"], -x["signal"],
                                     x["ssid"].lower()))
    print(json.dumps({"ok": True, "networks": networks},
                     ensure_ascii=False))
    return 0

def state():
    c1, out1, err1 = run(["nmcli", "-t", "-f", "WIFI", "general"])
    c2, out2, err2 = run([
        "nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION",
        "device", "status"
    ])
    enabled = out1.strip() == "enabled"
    connected, connection = False, ""
    for line in out2.splitlines():
        p = line.split(":", 3)
        if len(p) == 4 and p[1] == "wifi":
            connected = p[2] == "connected"
            connection = p[3] if connected else ""
            break
    print(json.dumps({"ok": c1 == 0 and c2 == 0,
                      "enabled": enabled,
                      "connected": connected,
                      "connection": connection},
                     ensure_ascii=False))
    return 0 if c1 == 0 and c2 == 0 else 1

def connect(ssid, password=None):
    cmd = ["nmcli", "device", "wifi", "connect", ssid]
    if password is not None:
        cmd += ["password", password]
    code, out, err = run(cmd)
    message = err.strip() or out.strip()
    print(json.dumps({
        "ok": code == 0,
        "ssid": ssid,
        "requires_password": code != 0 and password is None,
        "message": message or ("Connected" if code == 0 else "Connection failed")
    }, ensure_ascii=False))
    return code

def main():
    if len(sys.argv) < 2:
        print("Usage: wifi.py scan|state|connect SSID [PASSWORD]", file=sys.stderr)
        return 2
    if sys.argv[1] == "scan":
        return scan()
    if sys.argv[1] == "state":
        return state()
    if sys.argv[1] == "connect" and len(sys.argv) >= 3:
        return connect(sys.argv[2], sys.argv[3] if len(sys.argv) >= 4 else None)
    print("Invalid arguments", file=sys.stderr)
    return 2

if __name__ == "__main__":
    raise SystemExit(main())
