ENTRY(_start)
SECTIONS {
  . = 0x100;
  .text : { *(.text.start) *(.text) }
  .data : { *(.data) }
  /DISCARD/ : { *(.note*) *(.comment*) }
}
