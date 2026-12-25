#!/usr/bin/env python3
"""Names the tests that started but never finished in a `flutter test`
JSON report (`--file-reporter json:<file>`): the culprits of a hung shard.

Usage: tool/ci_hang_report.py report.json
"""
import json
import sys


def main(path: str) -> int:
    tests: dict[int, dict] = {}
    done: set[int] = set()
    last_start: tuple[float, str] | None = None
    finished = False  # the run's closing "done" event was written
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            try:
                e = json.loads(line)
            except ValueError:
                continue  # a killed run can leave a half-written last line
            kind = e.get("type")
            if kind == "testStart":
                t = e["test"]
                tests[t["id"]] = t
                if not t.get("name", "").startswith("loading "):
                    last_start = (e["time"] / 1000, t["name"])
            elif kind == "done":
                finished = True
            elif kind == "testDone":
                done.add(e["testID"])
    running = [
        t for i, t in tests.items() if i not in done and "loading" not in t["name"]
    ]
    if running:
        print("Tests started but never finished (the likely hang):")
        for t in running:
            print(f"  - {t['name']}  [{t.get('url', '?')}]")
    elif finished:
        print("All tests finished: an ordinary failure, not a hang.")
    elif last_start:
        print(f"All started tests finished; last one: {last_start[1]}")
        print("The process hung after the tests (teardown / leaked timer).")
    else:
        print("No test events in the report.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
