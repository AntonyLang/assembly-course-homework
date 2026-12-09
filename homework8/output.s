.intel_syntax noprefix
.code16
.arch i8086
.global put_u32, put_char
.section .text
put_char:
    push ax
    push bx
    push cx
    push dx
    push si
    mov ah, 2
    int 0x21
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
# DX:AX unsigned value. Two word divisions per decimal digit.
put_u32:
    push bx
    push cx
    push di
    push si
    xor cx, cx
    mov bx, 10
collect:
    mov si, ax
    mov ax, dx
    xor dx, dx
    div bx
    mov di, ax
    mov ax, si
    div bx
    push dx
    inc cx
    mov dx, di
    or di, ax
    jnz collect
emit:
    pop dx
    add dl, '0'
    call put_char
    loop emit
    pop si
    pop di
    pop cx
    pop bx
    ret
