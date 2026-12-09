.intel_syntax noprefix
.code16
.arch i8086
.global fill_table, rows
.section .text
fill_table:
    mov si, OFFSET FLAT:revenue
    mov di, OFFSET FLAT:staff
    mov bx, OFFSET FLAT:rows
    mov cx, 21
row:
    mov ax, WORD PTR [si]
    mov dx, WORD PTR [si+2]
    mov bp, WORD PTR [di]
    cmp dx, bp
    jae division_error
    mov WORD PTR [bx+5], ax
    mov WORD PTR [bx+7], dx
    mov WORD PTR [bx+10], bp
    div bp
    mov WORD PTR [bx+13], ax
    add si, 4
    add di, 2
    add bx, 16
    loop row
    clc
    ret
division_error:
    stc
    ret
.section .data
revenue:
    .long 16,22,382,1356,2390,8000,16000,24486,50065,97479,140417,197514,345980,590827,803530,1183000,1843000,2759000,3753000,4649000,5937000
staff:
    .word 3,7,9,13,28,38,130,220,476,778,1001,1442,2258,2793,4037,5635,8226,11542,14430,15257,17800
rows:
.irp Y,1975,1976,1977,1978,1979,1980,1981,1982,1983,1984,1985,1986,1987,1988,1989,1990,1991,1992,1993,1994,1995
    .byte 48+(\Y/1000),48+((\Y/100)%10),48+((\Y/10)%10),48+(\Y%10),32
    .long 0
    .byte 32
    .word 0
    .byte 32
    .word 0
    .byte 32
.endr
