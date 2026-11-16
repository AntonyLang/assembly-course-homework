.8086

data segment para public 'DATA'
year dw 0
month dw 0
first_weekday dw 0
day_count dw 0
leap dw 0
year_prompt db 'Please input year (1900-2099): $'
month_prompt db 'Please input month (1-12): $'
year_buffer db 5,0,5 dup(0)
month_buffer db 3,0,3 dup(0)
week_header db 'Su Mo Tu We Th Fr Sa',0dh,0ah,'$'
month_days db 31,28,31,30,31,30,31,31,30,31,30,31
month_names dw offset jan,offset feb,offset mar,offset apr
            dw offset may,offset jun,offset jul,offset aug
            dw offset sep,offset oct,offset nov,offset dec_name
jan db 'January$'
feb db 'February$'
mar db 'March$'
apr db 'April$'
may db 'May$'
jun db 'June$'
jul db 'July$'
aug db 'August$'
sep db 'September$'
oct db 'October$'
nov db 'November$'
dec_name db 'December$'
data ends

stack_space segment para stack 'STACK'
    dw 256 dup(0)
stack_space ends

main_code segment para public 'CODE'
assume cs:main_code,ds:data,ss:stack_space
start:
    mov ax,data
    mov ds,ax
    mov dx,offset year_prompt
    mov ah,09h
    int 21h
    mov dx,offset year_buffer
    call read_decimal
    mov year,ax
    call print_newline
    mov dx,offset month_prompt
    mov ah,09h
    int 21h
    mov dx,offset month_buffer
    call read_decimal
    mov month,ax
    call print_newline
    call print_newline
    push year
    push month
    call far ptr calendar_month
    call print_calendar
    mov ax,4c00h
    int 21h

print_calendar proc near
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov ax,year
    call print_decimal
    mov dl,' '
    call put_char
    mov si,month
    dec si
    shl si,1
    mov dx,month_names[si]
    mov ah,09h
    int 21h
    call print_newline
    mov dx,offset week_header
    mov ah,09h
    int 21h
    mov cx,first_weekday
    jcxz begin_days
blank_cell:
    mov dl,' '
    call put_char
    call put_char
    call put_char
    loop blank_cell
begin_days:
    mov bx,first_weekday
    mov di,1
next_day:
    mov ax,di
    cmp ax,10
    jae two_digits
    mov dl,' '
    call put_char
two_digits:
    call print_decimal
    inc di
    inc bx
    cmp bx,7
    jne same_week
    call print_newline
    xor bx,bx
    cmp di,day_count
    jbe next_day
    jmp short calendar_done
same_week:
    cmp di,day_count
    ja last_line
    mov dl,' '
    call put_char
    jmp short next_day
last_line:
    call print_newline
calendar_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_calendar endp

put_char proc near
    push ax
    mov ah,02h
    int 21h
    pop ax
    ret
put_char endp
include dosio.inc
main_code ends

date_code segment para public 'CODE'
assume cs:date_code,ds:data,ss:stack_space
; Stack arguments: push year, push month, far CALL. Results go to data.
calendar_month proc far
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov ax,[bp+8]
    call is_leap
    mov leap,ax
    mov bx,1                 ; 1900-01-01 was Monday; Sunday=0.
    mov cx,1900
count_years:
    cmp cx,[bp+8]
    jae count_months
    mov ax,cx
    call is_leap
    add bx,365
    add bx,ax
    mov ax,bx
    xor dx,dx
    mov si,7
    div si
    mov bx,dx                ; Reduce each year, avoiding 16-bit overflow.
    inc cx
    jmp short count_years
count_months:
    xor si,si
    mov di,[bp+6]
    dec di
month_loop:
    cmp si,di
    jae finish_date
    xor ax,ax
    mov al,month_days[si]
    cmp si,1
    jne ordinary_month
    add ax,leap
ordinary_month:
    add bx,ax
    inc si
    jmp short month_loop
finish_date:
    xor ax,ax
    mov al,month_days[si]
    cmp si,1
    jne save_length
    add ax,leap
save_length:
    mov day_count,ax
    mov ax,bx
    xor dx,dx
    mov si,7
    div si
    mov first_weekday,dx
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    retf 4
calendar_month endp

; AX=year, return AX=0 or 1. Preserve BX and DX.
is_leap proc near
    push bx
    push dx
    mov bx,400
    xor dx,dx
    div bx
    cmp dx,0
    je leap_year
    mov ax,dx
    mov bx,100
    xor dx,dx
    div bx
    cmp dx,0
    je common_year
    mov ax,dx
    mov bx,4
    xor dx,dx
    div bx
    cmp dx,0
    jne common_year
leap_year:
    mov ax,1
    jmp short leap_done
common_year:
    xor ax,ax
leap_done:
    pop dx
    pop bx
    ret
is_leap endp
date_code ends
end start
