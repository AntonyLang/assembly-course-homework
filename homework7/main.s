.intel_syntax noprefix
.code16
.arch i8086
.include "trace.inc"
.section .main,"ax"
.global start, near_call, far_call, near_done, far_done
.global month_days, year, month, trace_records
.extern date_calc_offset, dates_segment, print_calendar, show_trace, print_dollar, newline

start:
    xor bx,bx
    cmp byte ptr [0x80],3
    jb set_ds
    cmp byte ptr [0x82],'/'
    jne set_ds
    mov bl, byte ptr [0x83]
    and bl, 0xdf
    cmp bl,'T'
    je set_ds
    xor bx,bx
set_ds:
    push cs
    pop ds
    mov byte ptr [trace_flag],bl
    mov ax,0xcdcd
    push ax
    mov ax,0xabab
    push ax

read_year:
    mov dx,offset prompt_year
    call print_dollar
    call read_decimal
    jc bad_year
    cmp ax,1900
    jb bad_year
    cmp ax,2099
    ja bad_year
    mov word ptr [year],ax
    jmp read_month
bad_year:
    call invalid_input
    jmp read_year
read_month:
    mov dx,offset prompt_month
    call print_dollar
    call read_decimal
    jc bad_month
    cmp ax,1
    jb bad_month
    cmp ax,12
    ja bad_month
    mov word ptr [month],ax
    jmp compute
bad_month:
    call invalid_input
    jmp read_month
compute:
    push word ptr [year]
    push word ptr [month]
    SNAP trace_records+30, far_call
far_call:
    # Direct intersegment CALL opcode plus a relocated target segment.
    .byte 0x9a
    .word date_calc_offset, dates_segment
far_done:
    SNAP trace_records+50, far_done
    SNAP trace_records, near_call
near_call:
    call print_calendar
near_done:
    SNAP trace_records+20, near_done
    cmp byte ptr [trace_flag],0
    je done
    call show_trace
done:
    add sp,4
    mov ax,0x4c00
    int 0x21

# AX=value, CF set for a blank, non-numeric or overlong line.
read_decimal:
    mov byte ptr [input+1],0
    mov ah,0x0a
    mov dx,offset input
    int 0x21
    call newline
    mov cl,byte ptr [input+1]
    xor ch,ch
    jcxz invalid
    cmp cx,4
    ja invalid
    mov si,offset input+2
    xor ax,ax
    mov bx,10
parse_digit:
    mov dl,byte ptr [si]
    sub dl,'0'
    cmp dl,9
    ja invalid
    xor dh,dh
    mov di,dx
    mul bx
    add ax,di
    inc si
    loop parse_digit
    clc
    ret
invalid:
    stc
    ret

invalid_input:
    mov dx,offset bad_input
    call print_dollar
    inc byte ptr [bad_count]
    cmp byte ptr [bad_count],8
    jb retry
    mov dx,offset abort_msg
    call print_dollar
    mov ax,0x4c01
    int 0x21
retry:
    ret

.section .data
trace_flag: .byte 0
bad_count: .byte 0
prompt_year: .ascii "Please input year (1900-2099): $"
prompt_month: .ascii "Please input month (1-12): $"
bad_input: .ascii "Invalid input. Try again.\r\n$"
abort_msg: .ascii "Too many invalid input lines.\r\n$"
input: .byte 8,0
       .space 8
year: .word 0
month: .word 0
month_days: .byte 31,28,31,30,31,30,31,31,30,31,30,31
trace_records: .space 60
