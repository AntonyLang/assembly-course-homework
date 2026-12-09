.intel_syntax noprefix
.code16
.arch i8086
.section .text.start,"ax"
.global _start
.extern fill_table, rows, put_u32, put_char
_start:
    push cs
    pop ds
    call fill_table
    jc bad
    mov si, OFFSET FLAT:rows
    mov cx, 21
next_row:
    push cx
    xor bx, bx
year_digit:
    mov dl, BYTE PTR [si+bx]
    call put_char
    inc bx
    cmp bx, 4
    jb year_digit
    call tab_char
    mov ax, WORD PTR [si+5]
    mov dx, WORD PTR [si+7]
    call put_u32
    call tab_char
    mov ax, WORD PTR [si+10]
    xor dx, dx
    call put_u32
    call tab_char
    mov ax, WORD PTR [si+13]
    xor dx, dx
    call put_u32
    mov dl, 13
    call put_char
    mov dl, 10
    call put_char
    add si, 16
    pop cx
    loop next_row
    mov ax, 0x4c00
    int 0x21
bad:
    mov ax, 0x4c01
    int 0x21
tab_char:
    mov dl, 32
    jmp put_char
