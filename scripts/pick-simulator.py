#!/usr/bin/env python3
"""Read `xcrun simctl list devices available -j` on stdin and print one iPhone UDID.

Prefers an "iPhone 17" on the newest iOS runtime that has one, then any iPhone on the
newest runtime with iPhones.
"""
import json
import re
import sys

devices = json.load(sys.stdin)["devices"]


def version(runtime):
    m = re.search(r"iOS-(\d+)-(\d+)", runtime)
    return (int(m.group(1)), int(m.group(2))) if m else None


ios = sorted(((version(r), d) for r, d in devices.items() if version(r)), key=lambda x: x[0], reverse=True)
for preferred in ("iPhone 17", None):
    for _, devs in ios:
        for d in devs:
            if d.get("isAvailable", True) and d["name"].startswith("iPhone") and (preferred is None or d["name"] == preferred):
                print(d["udid"])
                sys.exit(0)
sys.exit("no available iPhone simulator found")
