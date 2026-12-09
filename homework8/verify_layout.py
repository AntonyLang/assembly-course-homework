"""Validate the linked binary's table template and dataset, not runtime output."""
from pathlib import Path
from struct import pack
source_rows=[list(map(int,l.split())) for l in Path("expected.tsv").read_text().splitlines()]
data=Path("PAYROLL.COM").read_bytes()
template=b"".join(pack("<4scIcHcHc",str(year).encode(),b" ",0,b" ",0,b" ",0,b" ") for year, *_ in source_rows)
dataset=b"".join(pack("<I",sales) for _,sales,*_ in source_rows)+b"".join(pack("<H",staff) for _,_,staff,_ in source_rows)
assert len(source_rows)==21 and len(template)==336
assert data.endswith(dataset+template)
print(f"{len(data)}-byte COM; 21 ordered years, both input arrays and all 16-byte record offsets verified")
