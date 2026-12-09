#!/usr/bin/env python3
"""Convert an xcodebuild test run to JUnit XML for CircleCI's store_test_results.

    xcresult-to-junit.py <Result.xcresult> <xcodebuild-test.log> <out.xml>

Uses `xcrun xcresulttool get test-results tests` (Xcode 16+) when it works and falls
back to parsing the "Test Case ... passed/failed" lines of the xcodebuild log.
"""
import json
import re
import subprocess
import sys
from collections import defaultdict
from xml.sax.saxutils import quoteattr, escape


def from_xcresult(path):
    out = subprocess.run(
        ["xcrun", "xcresulttool", "get", "test-results", "tests", "--path", path],
        capture_output=True, text=True, check=True,
    ).stdout
    cases = []

    def walk(node, bundle, suite):
        kind = node.get("nodeType")
        if kind == "Unit test bundle":
            bundle = node.get("name", bundle)
        elif kind == "Test Suite":
            suite = node.get("name", suite)
        elif kind == "Test Case":
            name = node.get("name", "").removesuffix("()")
            dur = node.get("durationInSeconds")
            if dur is None:
                m = re.match(r"([\d.]+)", str(node.get("duration", "0")))
                dur = float(m.group(1)) if m else 0.0
            failures = [c.get("name", "") for c in node.get("children", []) if c.get("nodeType") == "Failure Message"]
            cases.append((f"{bundle}.{suite}", name, node.get("result", "Passed").lower(), float(dur), failures))
            return
        for child in node.get("children", []):
            walk(child, bundle, suite)

    for n in json.loads(out).get("testNodes", []):
        walk(n, "", "")
    return cases


CASE_RE = [
    re.compile(r"Test Case '-\[(?P<cls>[\w.]+) (?P<name>\w+)\]' (?P<res>passed|failed|skipped) \((?P<dur>[\d.]+) seconds\)"),
    re.compile(r"Test [Cc]ase '(?P<cls>[\w.]+)\.(?P<name>\w+)\(\)' (?P<res>passed|failed|skipped) .*?\((?P<dur>[\d.]+) seconds\)"),
]
FAIL_RE = re.compile(r"error: -\[(?P<cls>[\w.]+) (?P<name>\w+)\] : (?P<msg>.*)")


def from_log(path):
    cases, failures = [], defaultdict(list)
    with open(path, errors="replace") as f:
        for line in f:
            m = FAIL_RE.search(line)
            if m:
                failures[(m["cls"], m["name"])].append(m["msg"])
                continue
            for rx in CASE_RE:
                m = rx.search(line)
                if m:
                    cases.append((m["cls"], m["name"], m["res"], float(m["dur"]), failures.get((m["cls"], m["name"]), [])))
                    break
    return cases


def main(xcresult, log, out):
    cases = []
    try:
        cases = from_xcresult(xcresult)
    except Exception as e:  # noqa: BLE001 - fall back to the log on any xcresulttool problem
        print(f"xcresulttool unavailable ({e}); parsing the xcodebuild log", file=sys.stderr)
    if not cases:
        cases = from_log(log)
    suites = defaultdict(list)
    for c in cases:
        suites[c[0]].append(c)
    lines = ['<?xml version="1.0" encoding="UTF-8"?>', "<testsuites>"]
    for suite, items in sorted(suites.items()):
        fails = sum(1 for c in items if c[2] == "failed")
        skips = sum(1 for c in items if c[2] == "skipped")
        total_time = sum(c[3] for c in items)
        lines.append(f'  <testsuite name={quoteattr(suite)} tests="{len(items)}" failures="{fails}" skipped="{skips}" time="{total_time:.3f}">')
        for cls, name, res, dur, msgs in items:
            lines.append(f'    <testcase classname={quoteattr(cls)} name={quoteattr(name)} time="{dur:.3f}">')
            if res == "failed":
                msg = "\n".join(msgs) or "failed"
                lines.append(f"      <failure message={quoteattr(msg.splitlines()[0])}>{escape(msg)}</failure>")
            elif res == "skipped":
                lines.append("      <skipped/>")
            lines.append("    </testcase>")
        lines.append("  </testsuite>")
    lines.append("</testsuites>")
    with open(out, "w") as f:
        f.write("\n".join(lines) + "\n")
    print(f"wrote {len(cases)} test cases in {len(suites)} suites to {out}")


if __name__ == "__main__":
    main(*sys.argv[1:4])
