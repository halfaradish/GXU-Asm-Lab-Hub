;====================================================
; 实验3：读取 CMOS RAM 日期时间信息并显示
; 输出格式：20YY-MM-DD, XXX, HH-MM-SS
;   星期 XXX：MON/TUE/WED/THU/FRI/SAT/SUN
; 环境：MASM 5.0 / 6.x（完整段格式，两者通用）
;====================================================

stk     segment stack
        db      100h dup(0)
stk     ends

data    segment
wtab    db      'SUNMONTUEWEDTHUFRISAT'   ;星期码1~7 → 周日~周六
data    ends

code    segment
        assume  cs:code,ds:data,ss:stk
start:
        mov     ax,data
        mov     ds,ax

;----- 读寄存器B：bit2=1二进制/0为BCD；bit1=1为24小时制 -----
        mov     al,0bh
        call    cmosread
        mov     bl,al

;----- 输出"20" -----
        mov     dl,'2'
        call    dispchar
        mov     dl,'0'
        call    dispchar

;----- 年 YY -----
        mov     al,09h
        call    cmosget
        call    dispdec2
        mov     dl,'-'
        call    dispchar

;----- 月 MM -----
        mov     al,08h
        call    cmosget
        call    dispdec2
        mov     dl,'-'
        call    dispchar

;----- 日 DD -----
        mov     al,07h
        call    cmosget
        call    dispdec2
        mov     dl,','
        call    dispchar
        mov     dl,' '
        call    dispchar

;----- 星期 XXX（CMOS：1=周日 … 7=周六）-----
        mov     al,06h
        call    cmosget
        call    dispweek
        mov     dl,','
        call    dispchar
        mov     dl,' '
        call    dispchar

;----- 时 HH（12小时制自动转为24小时制）-----
        mov     al,04h
        call    cmosread
        mov     ch,al              ;CH=原始值（bit7为PM标志）
        and     al,7fh             ;去掉PM标志
        test    bl,04h
        jnz     hbin
        call    bcd2bin
hbin:   test    bl,02h
        jnz     hdone              ;24小时制直接使用
        cmp     al,12
        jne     hnot12
        mov     al,0               ;12点按0点处理
hnot12: test    ch,80h
        jz      hdone              ;上午
        add     al,12              ;下午+12
hdone:  call    dispdec2
        mov     dl,'-'
        call    dispchar

;----- 分 MM -----
        mov     al,02h
        call    cmosget
        call    dispdec2
        mov     dl,'-'
        call    dispchar

;----- 秒 SS -----
        mov     al,00h
        call    cmosget
        call    dispdec2

;----- 回车换行并返回DOS -----
        mov     dl,0dh
        call    dispchar
        mov     dl,0ah
        call    dispchar
        mov     ax,4c00h
        int     21h

;====================================================
; cmosread：读CMOS一个字节。入口AL=寄存器号，出口AL=内容
;====================================================
cmosread proc
        push    dx
        out     70h,al
        in      al,71h
        pop     dx
        ret
cmosread endp

;====================================================
; cmosget：读CMOS并转为二进制（BCD模式时）。
; 入口AL=寄存器号，BL=寄存器B；出口AL=二进制值
;====================================================
cmosget proc
        call    cmosread
        test    bl,04h             ;bit2=0：BCD模式
        jz      conv
        ret
conv:   call    bcd2bin
        ret
cmosget endp

;====================================================
; bcd2bin：AL中的BCD码 → 二进制（如 59H → 59）
;====================================================
bcd2bin proc
        push    bx
        push    cx
        mov     ah,al
        and     al,0fh             ;AL=个位
        mov     cl,al              ;CL=个位
        mov     al,ah
        shr     al,1
        shr     al,1
        shr     al,1
        shr     al,1               ;AL=十位
        mov     ah,0
        mov     bl,10
        mul     bl                 ;AX=十位*10
        add     al,cl              ;+个位
        pop     cx
        pop     bx
        ret
bcd2bin endp

;====================================================
; dispdec2：显示AL中的两位十进制数（0~99）
;====================================================
dispdec2 proc
        push    ax
        push    bx
        push    cx
        push    dx
        mov     ah,0
        mov     bl,10
        div     bl                 ;AL=十位，AH=个位
        mov     ch,ah
        mov     dl,al
        add     dl,'0'
        mov     ah,2
        int     21h
        mov     dl,ch
        add     dl,'0'
        mov     ah,2
        int     21h
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
dispdec2 endp

;====================================================
; dispweek：显示星期。入口AL=1~7（1=周日）
;====================================================
dispweek proc
        push    ax
        push    bx
        push    cx
        push    dx
        dec     al
        cmp     al,6
        jbe     wok
        xor     al,al              ;越界保护
wok:    mov     ah,3
        mul     ah                 ;AX=(n-1)*3
        mov     si,ax
        mov     cx,3
wloop:  mov     dl,wtab[si]
        mov     ah,2
        int     21h
        inc     si
        loop    wloop
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
dispweek endp

;====================================================
; dispchar：显示DL中的一个字符
;====================================================
dispchar proc
        push    ax
        push    dx
        mov     ah,2
        int     21h
        pop     dx
        pop     ax
        ret
dispchar endp

code    ends
        end     start
