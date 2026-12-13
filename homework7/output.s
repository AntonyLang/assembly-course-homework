.intel_syntax noprefix
.code16
.arch i8086
.include "trace.inc"
.section .output,"ax"
.global print_calendar, show_trace, print_dollar, newline
.extern year, month, trace_records
# BX=first weekday, CX=days. DOS write helpers preserve caller registers.
print_calendar:
    SNAP trace_records+10, print_calendar
    mov ax,word ptr [year]
    call print_decimal
    mov dl,' '
    call put_char
    mov si,word ptr [month]
    dec si
    shl si,1
    mov dx,word ptr [month_names+si]
    call print_dollar
    call newline
    mov dx,offset week_header
    call print_dollar
    mov si,bx
    mov di,1
blank_cells:
    or si,si
    jz days
    mov dl,' '
    call put_char
    call put_char
    call put_char
    dec si
    jmp blank_cells
days:
    mov ax,di
    cmp ax,10
    jae full_width
    mov dl,' '
    call put_char
full_width:
    call print_decimal
    inc di
    inc bx
    cmp bx,7
    je week_end
    cmp di,cx
    ja last_line
    mov dl,' '
    call put_char
    jmp days
week_end:
    call newline
    xor bx,bx
    cmp di,cx
    jbe days
    ret
last_line:
    call newline
    ret

print_dollar:
    push ax
    push dx
    mov ah,9
    int 0x21
    pop dx
    pop ax
    ret

newline:
    push dx
    mov dl,13
    call put_char
    mov dl,10
    call put_char
    pop dx
    ret

put_char:
    push ax
    push dx
    mov ah,2
    int 0x21
    pop dx
    pop ax
    ret

print_decimal:
    push ax
    push bx
    push cx
    push dx
    xor cx,cx
    mov bx,10
div10:
    xor dx,dx
    div bx
    push dx
    inc cx
    or ax,ax
    jnz div10
write_decimal:
    pop dx
    add dl,'0'
    call put_char
    loop write_decimal
    pop dx
    pop cx
    pop bx
    pop ax
    ret

show_trace:
    mov dx,offset trace_header
    call print_dollar
    mov bx,offset trace_labels
    mov si,offset trace_records
    mov di,6
trace_row:
    mov dl,byte ptr [bx]
    call put_char
    mov dl,byte ptr [bx+1]
    call put_char
    add bx,2
    mov cx,5
trace_word:
    mov dl,' '
    call put_char
    lodsw
    call print_hex
    loop trace_word
    call newline
    dec di
    jnz trace_row
    ret

print_hex:
    push cx
    mov cx,4
hex_word:
    rol ax,1
    rol ax,1
    rol ax,1
    rol ax,1
    mov dl,al
    and dl,0x0f
    add dl,'0'
    cmp dl,'9'
    jbe hex_digit
    add dl,7
hex_digit:
    call put_char
    loop hex_word
    pop cx
    ret

.section .data
trace_header: .ascii "TRACE CS IP SP TOS NEXT\r\n$"
# The two-character trace labels in output order.
trace_labels: .ascii "NBNENRFBFEFR"
week_header: .ascii "Su Mo Tu We Th Fr Sa\r\n$"
month_names: .word jan,feb,mar,apr,may,jun,jul,aug,sep,oct,nov,dec_name
jan: .ascii "January$"
feb: .ascii "February$"
mar: .ascii "March$"
apr: .ascii "April$"
may: .ascii "May$"
jun: .ascii "June$"
jul: .ascii "July$"
aug: .ascii "August$"
sep: .ascii "September$"
oct: .ascii "October$"
nov: .ascii "November$"
dec_name: .ascii "December$"
