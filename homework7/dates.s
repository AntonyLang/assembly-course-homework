.intel_syntax noprefix
.code16
.arch i8086
.include "trace.inc"
.section .dates,"ax"
.global date_calc
.extern month_days, trace_records, date_calc_offset
# Caller pushes year then month. Near calls here also use the dates segment.
# Result: BX=Sunday-zero weekday, CX=number of days.
date_calc:
    SNAP trace_records+40, date_calc_offset
    push bp
    mov bp,sp
    mov bx,1                   # 1900-01-01 was Monday.
    mov cx,1900
year_loop:
    cmp cx,word ptr [bp+8]
    jae target_year
    mov ax,cx
    call leap_year
    add bx,365
    add bx,ax
    call mod7
    inc cx
    jmp year_loop
target_year:
    mov ax,word ptr [bp+8]
    call leap_year
    mov di, ax
    xor si,si
    mov dx,word ptr [bp+6]
    dec dx
month_loop:
    xor ax,ax
    mov al,byte ptr [month_days+si]
    cmp si,1
    jne check_target
    add ax,di
check_target:
    cmp si,dx
    je calendar_ready
    add bx,ax
    inc si
    jmp month_loop
calendar_ready:
    mov cx,ax
    call mod7
    pop bp
    retf 4
mod7:
    mov ax,bx
    xor dx,dx
    mov si,7
    div si
    mov bx,dx
    ret
leap_year:
    push bx
    xor dx,dx
    mov bx,400
    div bx
    or dx,dx
    jz leap_yes
    mov ax,dx
    xor dx,dx
    mov bx,100
    div bx
    or dx,dx
    jz leap_no
    test dl,3
    jnz leap_no
leap_yes:
    mov ax,1
    pop bx
    ret
leap_no:
    xor ax,ax
    pop bx
    ret
