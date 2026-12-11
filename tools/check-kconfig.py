#!/usr/bin/env python3
"""Compare a kernel .config with AOSP's required Android kernel options.

usage: check-kconfig.py KERNEL_CONFIG AOSP_FRAGMENT [AOSP_FRAGMENT...]

Each AOSP fragment lists CONFIG_X=y/m/value or "# CONFIG_X is not set".
Prints a Markdown table of every option that differs and exits 0; the report
is evidence for the Android config fragment, not a pass/fail gate.
"""
import re
import sys


def parse(path):
    opts = {}
    for line in open(path, encoding="utf-8", errors="replace"):
        line = line.strip()
        m = re.match(r"^(CONFIG_[A-Za-z0-9_]+)=(.*)$", line)
        if m:
            opts[m.group(1)] = m.group(2)
            continue
        m = re.match(r"^# (CONFIG_[A-Za-z0-9_]+) is not set$", line)
        if m:
            opts[m.group(1)] = "n"
    return opts


def main():
    have = parse(sys.argv[1])
    rows = []
    for frag in sys.argv[2:]:
        for key, want in parse(frag).items():
            got = have.get(key, "n (absent)")
            ok = got.startswith("n") if want == "n" else got == want
            if not ok:
                rows.append((frag.rsplit("/", 2)[-2] + "/" + frag.rsplit("/", 1)[-1], key, want, got))
    print(f"{len(rows)} options differ from AOSP's requirements\n")
    print("| fragment | option | AOSP wants | Gravity kernel has |")
    print("|---|---|---|---|")
    for r in rows:
        print("| " + " | ".join(r) + " |")


if __name__ == "__main__":
    main()
