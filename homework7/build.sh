#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT HUP INT TERM
for part in main dates output; do
    as --32 "$part.s" -o "$out/$part.o"
done
ld -m elf_i386 -T dos.ld -o "$out/calendar.elf" "$out/main.o" "$out/dates.o" "$out/output.o"
objcopy -O binary "$out/calendar.elf" "$out/calendar.bin"
nm "$out/calendar.elf" > "$out/symbols"
python3 mz.py "$out/calendar.bin" "$out/symbols" CALENDAR.EXE
