# SS:SP is measured before our own pushes; fields are CS, IP, SP, [SP], [SP+2].
.macro SNAP slot, site
    push ax
    push bp
    mov bp, sp
    mov word ptr [\slot], cs
    mov ax, offset \site
    mov word ptr [\slot + 2], ax
    lea ax, [bp + 4]
    mov word ptr [\slot + 4], ax
    mov ax, word ptr [bp + 4]
    mov word ptr [\slot + 6], ax
    mov ax, word ptr [bp + 6]
    mov word ptr [\slot + 8], ax
    pop bp
    pop ax
.endm
