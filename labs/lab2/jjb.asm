;====================================================
; 实验2：显示九九乘法表
; 要求：9行9列；2号DOS功能调用输出TAB间隔；
;       调用DISPUIB输出乘积；调用DISPCRLF回车换行
; 环境：MASM 5.0 / 6.x（完整段格式，两者通用）
;====================================================

stk     segment stack
        db      100h dup(0)
stk     ends

code    segment
        assume  cs:code,ss:stk
start:
        mov     ax,stk
        mov     ss,ax
        mov     sp,100h

        mov     bl,1               ;BL=i，行号1~9
row1:   cmp     bl,9
        ja      over
        mov     bh,1               ;BH=j，列号1~9
col1:   cmp     bh,9
        ja      nextrow
        mov     al,bl
        mul     bh                 ;AX=i*j（<=81）
        call    DISPUIB            ;无符号整型字节输出
        mov     ah,2               ;2号功能：输出TAB
        mov     dl,9
        int     21h
        inc     bh
        jmp     col1
nextrow:
        call    DISPCRLF           ;回车换行
        inc     bl
        jmp     row1
over:
        mov     ax,4c00h
        int     21h

;----- DISPUIB：十进制显示AL中的无符号整数字节 -----
DISPUIB proc
        push    ax
        push    bx
        push    cx
        push    dx
        mov     ah,0
        mov     cx,0
        mov     bl,10
dloop:  div     bl                 ;AL=商，AH=余数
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

;----- DISPCRLF：显示回车换行 -----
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

code    ends
        end     start
