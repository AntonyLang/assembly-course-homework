import struct
import sys
from pathlib import Path

image, symbols, output = map(Path, sys.argv[1:])
sym = {name: int(addr, 16) for addr, typ, name in
       (line.split() for line in symbols.read_text().splitlines())}
data = image.read_bytes()
at = sym["far_call"]
assert data[at] == 0x9A
assert struct.unpack_from("<HH", data, at+1) == (sym["date_calc_offset"], sym["dates_segment"])
assert data[sym["near_call"]] == 0xE8
assert sym["dates_segment"] > 0
header_size = 32
file_size = header_size + len(data)
stack_segment = (len(data)+15)//16
# Reserve 1024 stack bytes above the program image.
header = struct.pack("<2s13H", b"MZ", file_size % 512, (file_size+511)//512,
                     1, header_size//16, 64, 64, stack_segment, 1024, 0,
                     sym["start"], 0, 28, 0)
header += struct.pack("<HH", at+3, 0)
assert len(header) == header_size
output.write_bytes(header+data)
