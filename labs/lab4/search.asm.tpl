;====================================================
; 实验4：字符串搜索（串操作指令 + 直接写显示缓冲区）
; 要求：数据段自拟正文串与模式串（本人姓名全拼）；
;       第 1 行显示模式串，第 2 行起显示正文串，
;       正文中的模式串命中处按“高亮闪烁”属性显示。
; 属性字节：bit7=闪烁 bit6~4=背景RGB bit3=高亮 bit2~0=前景RGB
;   71h 白底蓝字（正文）    74h 白底红字（模式串行）
;   7Eh 白底亮黄字（hello world!）
;   0CFh 红底闪烁亮白字（模式串命中处，即“红底高亮闪烁”）
; 环境：MASM 5.0 / 6.x（完整段格式，两者通用）+ DOSBox
;====================================================

stk     segment stack
        db      100h dup(0)
stk     ends

data    segment
;----- 正文串（自拟，多处含本人姓名全拼；小写/缺 '!' 的
;      hello world 不应被命中，用来验证精确匹配） -----
text    db      'bcdjkdvfjdkfjhello world!bc%%NAMEPY%%vueihello world!jvijkdv'
        db      'fjdkfjhello world!bc%%NAMEPY%% euihvueihello world!jvijkdvfjd'
        db      'kfj%%NAMEPY%%bchew euihvueihello world!jvir%%NAMEPY%%fjggfj'
        db      'jdkfjhello world!bc%%NAMEPY%% euihvueihello world hello world'
        db      'jkdvfjdkfjhello world!bc%%NAMEPY%%vueihello world!vj vfjggfj'
        db      'heuihvueihello world!jvijkdvfjdkfjbc%%NAMEPY%%endxvbfjggfj'
tlen    equ     $-text                 ;正文串长度
;----- 待搜索串（模式串）：本人姓名全拼 -----
msg     db      '%%NAMEPY%%'
plen    equ     $-msg                  ;模式串长度
;----- 次要搜索目标：hello world!（参考截图中以黄色显示） -----
hmsg    db      'hello world!'
hlen    equ     $-hmsg
;----- 命中标志数组：1=该字符被某个命中的子串覆盖 -----
mflag   db      tlen dup(0)            ;模式串覆盖标志
hflag   db      tlen dup(0)            ;hello world! 覆盖标志
;----- 显示缓冲：第0行80个字 + 正文各字符的 字符+属性 字 -----
dbuf    dw      ((tlen+159)/80)*80 dup(0)
data    ends

code    segment
        assume  cs:code,ds:data,es:data,ss:stk
start:
        mov     ax,data
        mov     ds,ax
        mov     es,ax                  ;串指令需要 ES:DI 指向正文/缓冲
        cld                            ;串操作正向（DF=0）

;----- 用串指令搜索，命中位置登记到标志数组 -----
        mov     bx,offset mflag
        mov     si,offset msg
        mov     cx,plen
        call    find                   ;搜模式串（姓名全拼）
        mov     bx,offset hflag
        mov     si,offset hmsg
        mov     cx,hlen
        call    find                   ;搜 hello world!

;----- 组显示缓冲：第0行 = 模式串行 -----
        mov     di,offset dbuf
        mov     ax,7120h               ;71h白底蓝字 + 空格
        mov     cx,80
        rep     stosw                  ;整行先填白底蓝字空格
        mov     si,offset msg
        mov     di,offset dbuf
        mov     cx,plen
prow:   lodsb                          ;AL=模式串字符
        mov     ah,74h                 ;白底红字
        stosw                          ;字符+属性 写入缓冲
        loop    prow

;----- 组显示缓冲：正文各字符的 字符+属性 字 -----
        mov     si,offset text
        mov     di,offset dbuf+160     ;跳过第0行的80个字
        mov     bx,0                   ;BX=正文字符索引
        mov     cx,tlen
brow:   lodsb                          ;AL=正文字符
        mov     ah,71h                 ;默认：白底蓝字
        cmp     byte ptr mflag[bx],0
        jz      bnohit
        mov     ah,0cfh                ;命中模式串：红底闪烁亮白字
        jmp     short bsto
bnohit: cmp     byte ptr hflag[bx],0
        jz      bsto
        mov     ah,7eh                 ;命中 hello world!：白底亮黄字
bsto:   stosw
        inc     bx
        loop    brow

;----- 一次写入显存：B800:0000=第0行，B800:00A0=正文 -----
        mov     ax,0b800h
        mov     es,ax
        mov     si,offset dbuf
        xor     di,di
        mov     cx,80
        rep     movsw                  ;第0行（模式串行）
        mov     di,0a0h                ;第1行0列 = 字节偏移160
        mov     cx,tlen
        rep     movsw                  ;正文（字符+属性交替）

;----- 光标移到正文下一行行首，退出后提示符不遮住显示 -----
        mov     ax,tlen
        add     ax,79
        mov     bl,80
        div     bl                     ;AL=正文占用的行数(向上取整)
        inc     al
        mov     dh,al                  ;DH=光标行
        mov     dl,0                   ;DL=光标列
        mov     bh,0                   ;BH=页号
        mov     ah,2
        int     10h

        mov     ax,4c00h
        int     21h

;====================================================
; find：用串指令在正文中查找子串
; 入口：BX=命中标志数组偏移，SI=子串偏移(DS段)，CX=子串长度
; 说明：ES:DI 依次指向正文每个可能的起点，REPE CMPSB 将
;       DS:[SI] 与 ES:[DI] 逐字节比较；全部相同（ZF=1）即命中，
;       把命中覆盖的 CX 个字符在标志数组中登记为 1。
; 出口：无（AX/CX/DX/SI/DI 均保护）
;====================================================
find    proc
        push    ax
        push    cx
        push    dx
        push    si
        push    di
        jcxz    fdone                  ;长度为0：无需查找
        mov     di,offset text         ;ES:DI=正文开头
        mov     ax,tlen
        sub     ax,cx
        jc      fdone                  ;正文比子串短：无匹配
        inc     ax                     ;AX=参与比较的起点个数
        mov     dx,cx                  ;DX=子串长度（每轮恢复CX用）
fpos:   mov     cx,dx                  ;CX=本次比较的字节数
        push    si
        push    di
        repe    cmpsb                  ;逐字节比较，遇不同字符停止
        pop     di                     ;DI=本轮正文起点
        pop     si                     ;SI=复位到子串开头
        jnz     fnext                  ;未完全匹配 → 试下一起点
        push    di
        sub     di,offset text         ;DI=命中起点在正文中的索引
        mov     cx,dx                  ;CX=子串长度
fmark:  mov     byte ptr [bx+di],1     ;登记命中覆盖的每个字符
        inc     di
        loop    fmark
        pop     di
fnext:  inc     di                     ;正文起点后移一个字符
        dec     ax                     ;还剩的起点个数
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
