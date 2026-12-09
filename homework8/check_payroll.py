"""Compare redirected PAYROLL.COM output against the independent 21-row reference."""
import argparse
from pathlib import Path
import re


def read_rows(path):
    rows = []
    with path.open("r", encoding="ascii", newline=None) as stream:
        for number, line in enumerate(stream, 1):
            s = line.strip()
            if not s:
                raise ValueError(f"{path.name}:{number}: unexpected blank line")
            if not re.fullmatch(r"[0-9]+(?:[ \t]+[0-9]+){3}", s):
                raise ValueError(f"{path.name}:{number}: expected exactly four decimal columns")
            rows.append(tuple(map(int, s.split())))
    return rows


def check(actual, expected):
    if len(actual) != 21 or len(expected) != 21:
        raise ValueError(f"expected 21 rows, got actual={len(actual)} reference={len(expected)}")
    for year, (got, want) in enumerate(zip(actual, expected), 1975):
        if want[0] != year or want[2] <= 0 or want[3] != want[1] // want[2]:
            raise ValueError(f"invalid independent reference at year {year}: {want}")
        if got != want:
            raise ValueError(f"year {year}: actual={got}, expected={want}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("output", type=Path)
    parser.add_argument("reference", type=Path)
    args = parser.parse_args()
    try:
        check(read_rows(args.output), read_rows(args.reference))
    except (ValueError, OSError) as exc:
        parser.exit(1, f"FAIL: {exc}\n")
    print("PASS: 21/21 rows (1975–1995) and all 84 cells match exactly.")


if __name__ == "__main__":
    main()
