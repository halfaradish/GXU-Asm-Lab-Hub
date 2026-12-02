;====================================================
; 实验5：菜单选择（多分支结构）
; 要求：菜单选项
;   A/a：显示学号、姓名、班别信息
;   B/b：显示九九乘法表
;   C/c：读取 CMOS RAM 信息
;   D/d：字符串搜索
;   E/e：退出
;   选项不分大小写；执行完一项后返回菜单，E 退出。
; 环境：MASM 5.0 / 6.x（完整段格式，两者通用）+ DOSBox-X
; 说明：姓名/班别为 GBK 中文，run.bat 先执行 CHCP 936；
;       学号/姓名/班级/姓名全拼由 tools\gen.ps1 生成。
;====================================================

stk     segment stack
        db      100h dup(0)
stk     ends

data    segment
;----- 菜单文本 -----
menu_txt db '==================================================',13,10
         db '            ASM Lab 5 : Menu Selection',13,10
         db '==================================================',13,10,13,10
         db '   A/a : Student ID / name / class',13,10
         db '   B/b : 9x9 multiplication table',13,10
         db '   C/c : Read CMOS RAM date/time',13,10
         db '   D/d : String search (highlight)',13,10
         db '   E/e : Exit',13,10
         db '$'
selmsg  db 13,10,'Select (A-E): $'
badmsg  db 13,10,'Invalid choice, please try again.$'
waitmsg db 13,10,13,10,'Press any key to return to menu...$'
byemsg  db 13,10,'Goodbye!',13,10,'$'

;----- 选项 A：学号 / 姓名 / 班别（后两项为 GBK 中文） -----
atitle  db '-------- Student Information --------',13,10,13,10,'$'
aid     db 'Student ID : %%ID%%',13,10,'$'
aname   db 'Name       : %%NAME%%',13,10,'$'
aclass  db 'Class      : %%CLASS%%',13,10,'$'

;----- 选项 B：九九乘法表 -----
btitle  db '9x9 Multiplication Table',13,10,13,10,'$'

;----- 选项 C：CMOS RAM 日期时间 -----
ctitle  db 'CMOS RAM date/time:',13,10,13,10,'$'
wtab    db 'SUNMONTUEWEDTHUFRISAT'   ;星期码1~7 → 周日~周六

;----- 选项 D：字符串搜索（沿用实验4的正文/模式串） -----
text    db 'bcdjkdvfjdkfjhello world!bc%%NAMEPY%%vueihello world!jvijkdv'
        db 'fjdkfjhello world!bc%%NAMEPY%% euihvueihello world!jvijkdvfjd'
        db 'kfj%%NAMEPY%%bchew euihvueihello world!jvir%%NAMEPY%%fjggfj'
        db 'jdkfjhello world!bc%%NAMEPY%% euihvueihello world hello world'
        db 'jkdvfjdkfjhello world!bc%%NAMEPY%%vueihello world!vj vfjggfj'
        db 'heuihvueihello world!jvijkdvfjdkfjbc%%NAMEPY%%endxvbfjggfj'
tlen    equ     $-text                 ;正文串长度
msg     db      '%%NAMEPY%%'           ;模式串：本人姓名全拼
plen    equ     $-msg                  ;模式串长度
hmsg    db      'hello world!'         ;次要搜索目标
hlen    equ     $-hmsg
mflag   db      tlen dup(0)            ;模式串命中标志
hflag   db      tlen dup(0)            ;hello world! 命中标志
dbuf    dw      ((tlen+159)/80)*80 dup(0) ;显示缓冲：字符+属性

;----- 选项输入缓冲（INT 21H 0AH） -----
kbmax   db      8
kbact   db      0
kbbuf   db      8 dup(0)

data    ends

code    segment
        assume  cs:code,ds:data,es:data,ss:stk
start:
        mov     ax,stk
        mov     ss,ax
        mov     sp,100h
        mov     ax,data
        mov     ds,ax
        mov     es,ax
        cld

;===== 主循环：清屏 → 显示菜单 → 读入选项 → 多分支 =====
menu:   call    clrscr
        mov     ah,9
        mov     dx,offset menu_txt
        int     21h
        mov     ah,9
        mov     dx,offset selmsg
        int     21h

        mov     ah,0ah               ;缓冲输入一行（自动回显）
        mov     dx,offset kbmax
        int     21h
        call    crlf

;----- 取第一个非空格字符并转成大写 -----
        mov     si,offset kbbuf
        mov     cl,kbact
        mov     ch,0
scan:   jcxz    bad
        mov     al,[si]
        cmp     al,' '
        jne     getch
        inc     si
        dec     cx
        jmp     scan
getch:  cmp     al,'a'
        jb      upper
        cmp     al,'z'
        ja      upper
        sub     al,20h
upper:  cmp     al,'A'
        je      opt_a
        cmp     al,'B'
        je      opt_b
        cmp     al,'C'
        je      opt_c
        cmp     al,'D'
        je      opt_d
        cmp     al,'E'
        je      opt_e

bad:    mov     ah,9
        mov     dx,offset badmsg
        int     21h
        call    waitkey
        jmp     menu

;----- A/a：显示学号、姓名、班别 -----
opt_a:  call    clrscr
        mov     ah,9
        mov     dx,offset atitle
        int     21h
        mov     ah,9
        mov     dx,offset aid
        int     21h
        mov     ah,9
        mov     dx,offset aname
        int     21h
        mov     ah,9
        mov     dx,offset aclass
        int     21h
        call    waitkey
        jmp     menu

;----- B/b：九九乘法表 -----
opt_b:  call    clrscr
        mov     ah,9
        mov     dx,offset btitle
        int     21h
        call    table
        call    waitkey
        jmp     menu

;----- C/c：读取 CMOS RAM 日期时间 -----
opt_c:  call    clrscr
        mov     ah,9
        mov     dx,offset ctitle
        int     21h
        call    show_cmos
        call    waitkey
        jmp     menu

;----- D/d：字符串搜索（写 B800 显存高亮显示） -----
opt_d:  call    clrscr
        call    show_search
        call    waitkey
        jmp     menu

;----- E/e：退出 -----
opt_e:  mov     ah,9
        mov     dx,offset byemsg
        int     21h
        mov     ax,4c00h
        int     21h

;====================================================
; clrscr：清屏并把光标移到 0 行 0 列
;====================================================
clrscr  proc
        push    ax
        push    bx
        push    cx
        push    dx
        mov     ax,0600h             ;AL=0：清整个窗口
        mov     bh,07h               ;黑底白字属性
        xor     cx,cx                ;左上角 0,0
        mov     dx,184fh             ;右下角 24,79
        int     10h
        mov     ah,2
        xor     bh,bh
        xor     dx,dx
        int     10h
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
clrscr  endp

;====================================================
; crlf：输出回车换行
;====================================================
crlf    proc
        push    ax
        push    dx
        mov     ah,2
        mov     dl,13
        int     21h
        mov     dl,10
        int     21h
        pop     dx
        pop     ax
        ret
crlf    endp

;====================================================
; waitkey：显示提示并等待任意键（不显示按键）
;====================================================
waitkey proc
        push    ax
        push    dx
        mov     ah,9
        mov     dx,offset waitmsg
        int     21h
wk1:    mov     ah,7                 ;无回显输入
        int     21h
        test    al,al                ;扩展键先返回0，再读一次
        jz      wk1
        call    crlf
        pop     dx
        pop     ax
        ret
waitkey endp

;====================================================
; table：显示 9 行 9 列九九乘法表（来自实验2）
; 入口：无；出口：无（BX/CX/DX 已保护）
;====================================================
table   proc
        push    ax
        push    bx
        push    cx
        push    dx
        mov     bl,1                 ;BL=i，行号1~9
row1:   cmp     bl,9
        ja      tover
        mov     bh,1                 ;BH=j，列号1~9
col1:   cmp     bh,9
        ja      tnext
        mov     al,bl
        mul     bh                   ;AX=i*j（<=81）
        call    DISPUIB
        mov     ah,2                 ;输出TAB
        mov     dl,9
        int     21h
        inc     bh
        jmp     col1
tnext:  call    DISPCRLF
        inc     bl
        jmp     row1
tover:  pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
table   endp

;====================================================
; DISPUIB：十进制显示 AL 中的无符号整数字节（来自实验2）
;====================================================
DISPUIB proc
        push    ax
        push    bx
        push    cx
        push    dx
        mov     ah,0
        mov     cx,0
        mov     bl,10
dloop:  div     bl                   ;AL=商，AH=余数
        push    ax
        inc     cx
        mov     ah,0
        test    al,al
        jnz     dloop
ploop:  pop     ax
        mov     dl,ah
        add     dl,'0'
        mov     ah,2
        int     21h
        loop    ploop
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
DISPUIB endp

;====================================================
; DISPCRLF：显示回车换行（来自实验2）
;====================================================
DISPCRLF proc
        push    ax
        push    dx
        mov     ah,2
        mov     dl,0dh
        int     21h
        mov     dl,0ah
        int     21h
        pop     dx
        pop     ax
        ret
DISPCRLF endp

;====================================================
; show_cmos：读取 CMOS RAM 并显示
; 输出：20YY-MM-DD, XXX, HH-MM-SS（来自实验3）
;====================================================
show_cmos proc
        push    ax
        push    bx
        push    cx
        push    dx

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

;----- 星期 XXX（CMOS：1=周日 … 7=周六） -----
        mov     al,06h
        call    cmosget
        call    dispweek
        mov     dl,','
        call    dispchar
        mov     dl,' '
        call    dispchar

;----- 时 HH（12小时制自动转为24小时制） -----
        mov     al,04h
        call    cmosread
        mov     ch,al                ;CH=原始值（bit7为PM标志）
        and     al,7fh               ;去掉PM标志
        test    bl,04h
        jnz     hbin
        call    bcd2bin
hbin:   test    bl,02h
        jnz     hdone                ;24小时制直接使用
        cmp     al,12
        jne     hnot12
        mov     al,0                 ;12点按0点处理
hnot12: test    ch,80h
        jz      hdone                ;上午
        add     al,12                ;下午+12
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

;----- 回车换行 -----
        mov     dl,0dh
        call    dispchar
        mov     dl,0ah
        call    dispchar
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
show_cmos endp

;====================================================
; cmosread：读 CMOS 一个字节。入口 AL=寄存器号，出口 AL=内容
;====================================================
cmosread proc
        push    dx
        out     70h,al
        in      al,71h
        pop     dx
        ret
cmosread endp

;====================================================
; cmosget：读 CMOS 并转为二进制（BCD 模式时）
; 入口 AL=寄存器号，BL=寄存器B；出口 AL=二进制值
;====================================================
cmosget proc
        call    cmosread
        test    bl,04h               ;bit2=0：BCD模式
        jz      conv
        ret
conv:   call    bcd2bin
        ret
cmosget endp

;====================================================
; bcd2bin：AL 中的 BCD 码 → 二进制（如 59H → 59）
;====================================================
bcd2bin proc
        push    bx
        push    cx
        mov     ah,al
        and     al,0fh               ;AL=个位
        mov     cl,al                ;CL=个位
        mov     al,ah
        shr     al,1
        shr     al,1
        shr     al,1
        shr     al,1                 ;AL=十位
        mov     ah,0
        mov     bl,10
        mul     bl                   ;AX=十位*10
        add     al,cl                ;+个位
        pop     cx
        pop     bx
        ret
bcd2bin endp

;====================================================
; dispdec2：显示 AL 中的两位十进制数（0~99）
;====================================================
dispdec2 proc
        push    ax
        push    bx
        push    cx
        push    dx
        mov     ah,0
        mov     bl,10
        div     bl                   ;AL=十位，AH=个位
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
; dispweek：显示星期。入口 AL=1~7（1=周日）
;====================================================
dispweek proc
        push    ax
        push    bx
        push    cx
        push    dx
        dec     al
        cmp     al,6
        jbe     wok
        xor     al,al                ;越界保护
wok:    mov     ah,3
        mul     ah                   ;AX=(n-1)*3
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
; dispchar：显示 DL 中的一个字符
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

;====================================================
; show_search：字符串搜索 + 直接写 B800 显存
; 来自实验4：第0行显示模式串，第1行起显示正文；
; 命中模式串处红底闪烁亮白字，hello world! 白底亮黄字。
;====================================================
show_search proc
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        push    es
        mov     ax,data
        mov     es,ax
        cld

;----- 用串指令搜索，命中位置登记到标志数组 -----
        mov     bx,offset mflag
        mov     si,offset msg
        mov     cx,plen
        call    find
        mov     bx,offset hflag
        mov     si,offset hmsg
        mov     cx,hlen
        call    find

;----- 组显示缓冲：第0行 = 模式串行 -----
        mov     di,offset dbuf
        mov     ax,7120h             ;71h白底蓝字 + 空格
        mov     cx,80
        rep     stosw
        mov     si,offset msg
        mov     di,offset dbuf
        mov     cx,plen
prow:   lodsb
        mov     ah,74h               ;白底红字
        stosw
        loop    prow

;----- 组显示缓冲：正文各字符的 字符+属性 字 -----
        mov     si,offset text
        mov     di,offset dbuf+160
        mov     bx,0
        mov     cx,tlen
brow:   lodsb
        mov     ah,71h               ;默认：白底蓝字
        cmp     byte ptr mflag[bx],0
        jz      bnohit
        mov     ah,0cfh              ;命中模式串：红底闪烁亮白字
        jmp     short bsto
bnohit: cmp     byte ptr hflag[bx],0
        jz      bsto
        mov     ah,7eh               ;命中 hello world!：白底亮黄字
bsto:   stosw
        inc     bx
        loop    brow

;----- 一次写入显存：B800:0000=第0行，B800:00A0=正文 -----
        mov     ax,0b800h
        mov     es,ax
        mov     si,offset dbuf
        xor     di,di
        mov     cx,80
        rep     movsw
        mov     di,0a0h
        mov     cx,tlen
        rep     movsw

;----- 光标移到正文下一行行首 -----
        mov     ax,tlen
        add     ax,79
        mov     bl,80
        div     bl
        inc     al
        mov     dh,al
        mov     dl,0
        mov     bh,0
        mov     ah,2
        int     10h

        pop     es
        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
show_search endp

;====================================================
; find：用串指令在正文中查找子串（来自实验4）
; 入口：BX=命中标志数组偏移，SI=子串偏移(DS段)，CX=子串长度
; 出口：无（AX/CX/DX/SI/DI 均保护）
;====================================================
find    proc
        push    ax
        push    cx
        push    dx
        push    si
        push    di
        jcxz    fdone
        mov     di,offset text
        mov     ax,tlen
        sub     ax,cx
        jc      fdone
        inc     ax
        mov     dx,cx
fpos:   mov     cx,dx
        push    si
        push    di
        repe    cmpsb
        pop     di
        pop     si
        jnz     fnext
        push    di
        sub     di,offset text
        mov     cx,dx
fmark:  mov     byte ptr [bx+di],1
        inc     di
        loop    fmark
        pop     di
fnext:  inc     di
        dec     ax
        jnz     fpos
fdone:  pop     di
        pop     si
        pop     dx
        pop     cx
        pop     ax
        ret
find    endp

code    ends
        end     start
