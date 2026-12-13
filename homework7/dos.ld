SECTIONS
{
  . = 0;
  .text : { *(.main) *(.output) }
  . = ALIGN(16);
  dates_base = .;
  .dates : { *(.dates) }
  .data : { *(.data) }
  date_calc_offset = date_calc - dates_base;
  dates_segment = dates_base / 16;
  /DISCARD/ : { *(.note*) *(.comment*) *(.eh_frame*) }
}
