"""Validate guest CALENDAR.EXE output against Python and the actual MZ opcodes."""
import calendar
import re
import struct
import sys
from pathlib import Path

cases = ((1900, 2), (2000, 2), (2026, 11), (2099, 12), (2026, 2))
root = Path(sys.argv[1])
if sys.argv[2:] == ["--prepare"]:
    root.mkdir(parents=True, exist_ok=True)
    for i, inputs in enumerate((*cases[:4], (1899, 2026, 0, 2)), 1):
        # DOSBox's DOS buffered console read treats CR, not CRLF, as Enter.
        (root / f"IN{i}.TXT").write_bytes(
            ("\r".join(map(str, inputs)) + "\r").encode("ascii")
        )
    raise SystemExit
exe = (root / "CALENDAR.EXE").read_bytes()
assert exe[:2] == b"MZ"
header = 16 * struct.unpack_from("<H", exe, 8)[0]
image = exe[header:]
assert struct.unpack_from("<H", exe, 6)[0] == 1
fixup, fixup_segment = struct.unpack_from("<HH", exe, 28)
sun = calendar.TextCalendar(calendar.SUNDAY)
for i, (year, month) in enumerate(cases, 1):
    output = (root / f"OUT{i}.TXT").read_text()
    assert f"{year} {calendar.month_name[month]}" in output
    source = output.split("Su Mo Tu We Th Fr Sa\n", 1)[1].split("TRACE", 1)[0]
    weeks = [" ".join(f"{day:2}" if day else "  " for day in week).rstrip()
             for week in sun.monthdayscalendar(year, month)]
    assert source.splitlines() == weeks, (year, month, source)
    trace = {line[:2]: tuple(int(token, 16) for token in line.split()[1:])
             for line in output.splitlines()
             if re.fullmatch(r"(NB|NE|NR|FB|FE|FR)( [0-9A-F]{4}){5}", line)}
    nb, ne, nr, fb, fe, fr = [trace[key] for key in ("NB", "NE", "NR", "FB", "FE", "FR")]
    # Near CALL pushes a single return IP, keeps CS, and RET restores SP/top.
    assert image[nb[1]] == 0xE8
    rel, = struct.unpack_from("<h", image, nb[1] + 1)
    assert nr[1] == nb[1] + 3 and ne[1] == nr[1] + rel
    assert nb[0] == ne[0] == nr[0]
    assert ne[2] == nb[2] - 2 and ne[3:5] == (nr[1], nb[3])
    assert nr[2:] == nb[2:] == (0x3FC, 0xABAB, 0xCDCD)
    # Far CALL pushes return IP and CS; RETF 4 removes those and both arguments.
    assert image[fb[1]] == 0x9A and (fixup, fixup_segment) == (fb[1] + 3, 0)
    offset, segment = struct.unpack_from("<HH", image, fb[1] + 1)
    assert (fe[0], fe[1]) == (fb[0] + segment, offset) and segment != 0
    assert fr[0] == fb[0] and fr[1] == fb[1] + 5
    assert fe[2] == fb[2] - 4 and fe[3:] == (fr[1], fr[0])
    assert fb[3:] == (month, year) and fr[2:] == nb[2:]
    if i == 5:
        assert output.count("Invalid input. Try again.") == 2
    print(f"PASS {year:04}-{month:02}: calendar + near/far CALL/RET trace")
