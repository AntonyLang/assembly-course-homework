#!/bin/sh
set -eu
cd "$(dirname "$0")"
for f in main table output; do as --32 "$f.s" -o "$f.o"; done
ld -m elf_i386 -T dos.ld --oformat binary main.o table.o output.o -o PAYROLL.COM
python3 verify_layout.py
