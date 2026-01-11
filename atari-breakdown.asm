org 100h

section .data

; GAME VARIABLES
padmov dw 0
speedx dw 1   
speedy dw -2 
timeadder dw 2
note dw 1387
x dw 0
y dw 0
savekey db 0 
count dw 0
tempx dw 0 
ballminy dw 0
ballmaxy dw 0  
padminx dw 0
padmaxx dw 0 
savedcolor db 0
pady dw 185 
ballx dw 0 
bally dw 0 
ballrightx dw 0 
balltopy dw 0 
balldowny dw 0 
ballleftx dw 0
ballmiddlex dw 0 
balltempy dw 0
balltempx dw 0 
counter dw 10       
timerspeed dw 12 
cubcolor dw 0 
linecounter dw 0  
gamewinbol dw 0 
gameoverbol dw 0
brickcounter dw 0
destroyedbricks dw 0  
lifecounter dw 3 
lifeleft3 db 10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,"   lifes left : 3$"  
lifeleft2 db 13,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,"   lifes left : 2$" 
lifeleft1 db 13,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,"   lifes left : 1$" 
secounter dw 0 
milisecounter dw 0 
startx dw 0 
starty dw 0 
wallbol dw 0 
speedbol dw 0 
brickbol dw 0 

score_msg db "      Score:$" 
score dw 0                  ; Variable to hold the score
; --------------------

dollar db 0,0,0,0,0,'$'     ; Buffer for number printing
fasterbol dw 0 
slowbol dw 0
fastestball dw 2 
keybol dw 1  

; MENU STRINGS
msg_welcome db "WELCOME TO ATARI BREAKOUT",0
msg_authors db "CREATED BY ABEER AND WANIA",0
msg_continue db "PRESS ENTER TO CONTINUE",0

; INSTRUCTION STRINGS
msg_inst1 db "BREAK AS MANY BRICKS AS POSSIBLE",0
msg_inst2 db "Use LEFT ARROW to move left",0
msg_inst3 db "Use RIGHT ARROW to move right",0
msg_inst4 db "Press SPACE TO RESET",0
msg_inst5 db "Press S to slowdown",0
msg_inst6 db "Press F to speedup",0
msg_inst8 db "Press DOWN ARROW for Fastestball speed",0
msg_luck  db "G O O D    L U C K",0

; END GAME STRINGS
msg_gameover_txt db "G A M E   O V E R",0
msg_victory_txt  db "V I C T O R Y",0

section .text

start:
    mov ax, cs
    mov ds, ax
    mov es, ax
    mov ax, 13h
    int 10h

    ; --- SCREEN 1: WELCOME ---
    call ShowWelcomeScreen
wait_enter_1:
    mov ah, 0
    int 16h
    cmp al, 0Dh 
    jne wait_enter_1
    call cls 
    
    ; --- SCREEN 2: INSTRUCTIONS ---
    call ShowInstructionScreen
wait_enter_2:
    mov ah, 0
    int 16h
    cmp al, 0Dh 
    jne wait_enter_2

printagain: 
    call cls                                  
    call bricks
    mov dx, lifeleft3
    mov ah, 9 
    int 21h  
    
    mov dx, score_msg  
    int 21h 
    mov word [score], 0 ; Reset score to 0
    ; --------------------
    
    mov cx, 138 
    mov [x], cx 
    mov cx, [pady] 
    mov [y], cx
    call printboard
    mov word [lifecounter], 3 
    mov word [timerspeed], 5    

startgame:
    mov word [speedbol], 0 
    mov word [gameoverbol], 0 
    mov word [gamewinbol], 0 
    mov cx, 160               
    mov [ballx], cx
    mov cx, 100             
    mov [bally], cx
    mov al, 10   
    call ball
    mov ah, 0
    int 16h
    cmp al, 20h 
    je near printagain 
    mov ax, 2        
    mov [speedy], ax
    mov ax, 0        
    mov [speedx], ax 
    mov ax, [timerspeed] 
    add ax, 2 
    mov [timerspeed], ax 

game:
    mov ah, 0ch 
    mov al, 0 
    int 21h 
    
    call UpdateScoreDisplay ; Call the new score printer
    ; --------------------
    
    cmp word [gameoverbol], 1 
    jne gamenotover  
    jmp near gameover

gamenotover:
    cmp word [gamewinbol], 1 
    je near victory
    call delball
    call addtoball
    call vichecker
    call finalcheck
    mov al, 10 
    call ball 
    call checkhit
    call brickhit 
    call timeiskey
    cmp al, 39h
    jne next999 
    jmp near printagain

next999:
    cmp al, 1
    je near paus2  
    call keys 
    jmp near game  

victory:
    call cls 
    
    ; --- PRINT VICTORY (GREEN) ---
    mov dh, 12       ; Row (Center)
    mov dl, 14       ; Column (Center)
    mov ah, 2
    int 10h
    
    mov si, msg_victory_txt
    mov bl, 2        ; Color 2 = Green
    call PrintStringWithColor
    ; -----------------------------

    mov cx, 50
delayed_vic:
    push cx 
    call delayproc
    pop cx 
    loop delayed_vic
    mov ah, 0
    int 16h
    cmp al, 20h 
    jne exit2 
    jmp near printagain

exit2: 
    jmp near exit 

paus2:
    call UpdateScoreDisplay ; Keep score visible on pause
    mov cx, 10
delayed5:
    push cx 
    call delayproc
    pop cx 
    loop delayed5  

paus: 
    mov ah, 0ch 
    mov al, 0 
    int 21h
    in al, 64h
    cmp al, 10b 
    je paus 
    in al, 60h
    cmp al, 1ch 
    je near exit2 
    mov word [keybol], 1 
    call keys 
    cmp word [keybol], 1 
    je near paus2 
    cmp al, 1 
    jne near paus2 
    mov cx, 10
delayed4:
    push cx 
    call delayproc
    pop cx 
    loop delayed4 
    jmp near game 

gameover: 
    call delball 
    cmp word [lifecounter], 3 
    je two2go 
    cmp word [lifecounter], 2 
    je one2go 
    cmp word [lifecounter], 1  
    je go

two2go:
    mov ah, 2 
    mov bh, 0 
    mov dh, 0 
    mov dl, 0 
    int 10h
    mov dx, lifeleft2 
    mov ah, 9 
    int 21h 
    mov dx, score_msg    
    int 21h
    dec word [lifecounter]
    jmp near startgame
 
one2go:
    mov ah, 2 
    mov bh, 0 
    mov dh, 0 
    mov dl, 0 
    int 10h
    mov dx, lifeleft1 
    mov ah, 9 
    int 21h
    mov dx, score_msg    
    int 21h
    dec word [lifecounter]
    jmp near startgame

go: 
    call cls 
    
    ; --- PRINT GAME OVER (RED) ---
    mov dh, 12       ; Row (Center)
    mov dl, 12       ; Column (Center)
    mov ah, 2
    int 10h
    
    mov si, msg_gameover_txt
    mov bl, 4        ; Color 4 = Red
    call PrintStringWithColor
    ; -----------------------------

    mov cx, 50
delayed2:
    push cx 
    call delayproc
    pop cx 
    loop delayed2
    mov ah, 0
    int 16h
    cmp al, 20h 
    jne exit 
    jmp near printagain 

exit:
    mov ah, 0 
    mov al, 2 
    int 10h
    mov ax, 4c00h
    int 21h

; ============ PROCEDURES ============

; --- NEW SCREEN PROCEDURES ---

PrintStrAt:
    mov ah, 02h      
    mov bh, 00h
    int 10h
    
    mov si, bp       
print_loop_color:
    lodsb            
    cmp al, 0
    je end_print_color
    mov ah, 0Eh      
    int 10h
    jmp print_loop_color
end_print_color:
    ret

ShowWelcomeScreen:
    mov ax, 13h
    int 10h
    mov dh, 8        
    mov dl, 7        
    mov bh, 0        
    mov ah, 2
    int 10h
    mov si, msg_welcome
    mov bl, 14       
    call PrintStringWithColor
    mov dh, 11       
    mov dl, 7        
    mov ah, 2
    int 10h
    mov si, msg_authors
    mov bl, 11       
    call PrintStringWithColor
    mov dh, 14
    mov dl, 8
    mov ah, 2
    int 10h
    mov si, msg_continue
    mov bl, 15       
    call PrintStringWithColor
    ret

ShowInstructionScreen:
    mov ax, 13h
    int 10h
    mov dh, 2
    mov dl, 0
    mov ah, 2
    int 10h
    mov si, msg_inst1
    mov bl, 10 
    call PrintStringWithColor
    mov dh, 4
    mov ah, 2
    int 10h
    mov si, msg_inst2
    mov bl, 7 
    call PrintStringWithColor
    mov dh, 6
    mov ah, 2
    int 10h
    mov si, msg_inst3
    call PrintStringWithColor
    mov dh, 8
    mov ah, 2
    int 10h
    mov si, msg_inst4
    call PrintStringWithColor
    mov dh, 10
    mov ah, 2
    int 10h
    mov si, msg_inst5
    call PrintStringWithColor
    mov dh, 12
    mov ah, 2
    int 10h
    mov si, msg_inst6
    call PrintStringWithColor
    mov dh, 16
    mov ah, 2
    int 10h
    mov si, msg_inst8
    call PrintStringWithColor
    mov dh, 20
    mov dl, 12
    mov ah, 2
    int 10h
    mov si, msg_luck
    mov bl, 12 
    call PrintStringWithColor
    ret

PrintStringWithColor:
print_iter:
    lodsb
    cmp al, 0
    je done_p
    mov ah, 0Eh 
    int 10h
    jmp print_iter
done_p:
    ret


; --- ORIGINAL PROCEDURES ---

ball:
    mov cx, [ballx] 
    mov [balltempx], cx 
    add cx, 5 
    mov [ballrightx], cx 
    sub cx, 6 
    mov [ballleftx], cx 
    mov cx, [bally] 
    mov [balltempy], cx 
    mov [balltopy], cx 
    add cx, 5  
    mov [balldowny], cx 
    mov cx, [ballx] 
    inc cx 
    mov [ballmiddlex], cx  
    mov ah, 0ch 
    xor bx, bx   
    mov cx, 5    

nextballline:
    push cx 
    cmp cx, 5 
    je ballmaker 
    cmp cx, 1 
    je ballmaker 

    mov cx, [ballx]
    dec cx    
    mov [tempx], cx 
    mov cx, [bally] 
    inc cx 
    mov [bally], cx 
    mov cx, 5        
    jmp balline 

ballmaker:
    mov cx, [ballx]  
    mov [tempx], cx 
    mov cx, [bally] 
    inc cx 
    mov [bally], cx 
    mov cx, 3

balline:
    push cx 
    mov cx, [tempx] 
    mov dx, [bally]
    int 10h
    inc cx 
    mov [tempx], cx 
    pop cx 
    loop balline

    pop cx 
    loop nextballline
    ret 
    
bricks:
    mov bx, 0 
    mov dx, -1  
    mov ax, 40h 
    mov es, ax 
    mov ax, [es:6Ch]
    and al, 255     
    mov [savedcolor], al 
    mov cx, 5
    mov [linecounter], cx 
cubscreen:
    push cx
    mov [savedcolor], al 
    add al, cl 
    dec al
    inc dx 
    mov [y], dx 
    mov dx, -1  
    mov [x], dx
    mov cx, 8 

cubline:
    push cx 
    dec al
    cmp al, 222 
    ja secondblack 
    cmp al, 8 
    je gray 
    cmp al, 7 
    je gray 
    cmp al, 0 
    je black 
    cmp al, 15    
    jae whit  
    jmp next101

secondblack:
    mov al, 222 
    jmp next101 

whit:   
    cmp al, 32 
    jae next101 
    add al, 17 
    jmp next101 

gray:
    mov al, 6 
    jmp next101 

black: 
    mov al, 12
next101: 
    inc word [brickcounter] 
    call cube 
    pop cx 
    loop cubline
    pop cx
    mov [savedcolor], al 
    loop cubscreen
    ret  

cube:
    mov ah, 0ch 
    xor bx, bx  
    mov cx, 40 
cub_loop:
    push cx  
    mov cx, 10 
    mov dx, [x]
    inc dx 
    mov [x], dx 
    mov dx, [y]    

prp:
    push cx
    mov cx, [x]
    int 10h
    inc dx
    pop cx  
    loop prp
    pop cx 
    loop cub_loop
    ret 

finalcheck:
    mov bx, 0 
    mov dx, -1 
    mov cx, 0 
    mov [destroyedbricks], cx  
    mov cx, [linecounter]    
cubscreen2:
    push cx
    inc dx 
    mov [y], dx 
    mov dx, -1  
    mov [x], dx
    mov cx, 8 

cubline2:
    push cx 
    mov ah, 0dh 
    xor bx, bx 
    mov cx, [x] 
    mov [startx], cx 
    mov cx, [y] 
    mov [starty], cx  
    mov cx, 40 

cub2:
    push cx  
    mov cx, 10 
    mov dx, [x]
    inc dx 
    mov [x], dx 
    mov dx, [y]    

prp2:
    push cx
    mov cx, [x]
    int 10h
    cmp al, 0 
    je stoploop 
    inc dx
    pop cx  
    loop prp2
    pop cx 
    loop cub2
    jmp nextloop 

stoploop:
    pop cx 
    pop cx 
    mov cx, [startx] 
    mov [x], cx 
    mov cx, [starty] 
    mov [y], cx 
    mov al, 0 
    call cube 
    inc word [destroyedbricks] 

nextloop: 
    pop cx 
    loop cubline2
    pop cx 
    loop cubscreen2
    ret 

printboard:
    mov ax, [x] 
    mov [padminx], ax 
    mov al, 14
    mov ah, 0ch 
    mov dx, [pady]  
    mov cx, 48

prpb:
    push cx
    mov cx, [x]
    int 10h
    inc cx 
    mov [x], cx  
    pop cx  
    loop prpb  
    mov ax, [x]
    mov [padmaxx], ax  
    ret 

cls:
    mov ax, 13h 
    int 10h 
    ret

Beep:
    in al, 61h
    or al, 00000011b
    out 61h, al
    mov al, 0B6h
    out 43h, al
    mov ax, [note]
    out 42h, al
    mov al, ah
    out 42h, al
    mov cx, 8 
beeploop:
    push cx 
    call keycheck
    call delayproc
    pop cx 
    loop beeploop
    in al, 61h
    and al, 11111100b
    out 61h, al
    ret

paintcorrection:
    mov ah, 0dh 
    mov cx, 0 
    mov [x], cx 
    mov [savedcolor], cl 
    mov dx, [pady] 
    mov cx, 319

mispaint:
    push cx 
    mov cx, [x] 
    int 10h 
    inc cx 
    mov [x], cx
    cmp al, [savedcolor]
    jne potantialymissed  
    jmp lop 

potantialymissed:
    int 10h 
    cmp al, [savedcolor]
    jne lop 
    mov ah, 0ch 
    dec cx 
    int 10h 
    mov ah, 0dh
      
lop:
    mov [savedcolor], al
    pop cx 
    loop mispaint
    ret 

keycheck:
waitforkey:
    in al, 64h
    cmp al, 10b 
    je fin_key
    in al, 60h
    cmp al, 1 
    je fin_key 

    mov cx, [padmaxx]
    cmp cx, 317
    jae checkforleft

    mov cx, [padminx]
    cmp cx, 3 
    jbe checkforright

checkforleft: 
    ; CHANGED FROM 1Eh (A) TO 4Bh (LEFT ARROW)
    cmp al, 4Bh 
    je left
    mov cx, [padmaxx]
    cmp cx, 317 
    jae fin_key      

checkforright:
    ; CHANGED FROM 20h (D) TO 4Dh (RIGHT ARROW)
    cmp al, 4Dh 
    je right

fin_key:
    ret 

left:
    xor bx, bx 
    mov [padmov], bx
    mov dx, [pady] 
    mov ah, 0ch 
    mov al, 14
    mov cx, [padminx] 
    sub cx, 4
    mov [padminx], cx 
    mov [x], cx
    mov cx, 4
        
paintleft:
    push cx  
    mov cx, [x] 
    int 10h 
    inc cx
    mov [x], cx 
    pop cx 
    loop paintleft

    mov al, 0 
    mov cx, [padmaxx]
    sub cx, 4  
    mov [padmaxx], cx
    mov [x], cx
    mov cx, 4

delright:
    push cx  
    mov cx, [x] 
    int 10h 
    inc cx
    mov [x], cx 
    pop cx 
    loop delright

    call paintcorrection
    ret 

right:
    mov ax, 1 
    mov [padmov], ax 
    mov dx, [pady] 
    mov ah, 0ch 
    mov al, 0
    mov cx, [padminx] 
    add cx, 4
    mov [padminx], cx 
    mov [x], cx
    mov cx, 4
        
delleft:
    push cx  
    mov cx, [x] 
    int 10h 
    dec cx
    mov [x], cx 
    pop cx 
    loop delleft

    mov al, 14 
    mov cx, [padmaxx]
    mov [x], cx
    add cx, 4  
    mov [padmaxx], cx
    mov [x], cx
    mov cx, 4
        
paintright:
    push cx  
    mov cx, [x] 
    int 10h 
    dec cx
    mov [x], cx 
    pop cx 
    loop paintright

    call paintcorrection
    ret  

delball:
    mov cx, [balltempy]         
    mov [bally], cx
    mov cx, [balltempx]
    mov [ballx], cx       
    mov al, 0 
    call ball
    ret 

timeiskey:
    mov cx, [timerspeed] 
thekey:
    push cx 
    call delayproc 
    call keycheck
    inc word [milisecounter]
    pop cx 
    loop thekey 
    cmp word [milisecounter], 70 
    jae countsec 
    ret 

countsec:
    mov word [milisecounter], 0 
    inc word [secounter] 
    ret 

addtoball:
    cmp word [speedy], 0
    jge addtodown
    mov ax, [speedy]  
    add ax, [balltopy]    
    mov [bally], ax 
    jmp after 

addtodown: 
    mov ax, [speedy]  
    add ax, [balldowny]    
    mov [bally], ax

after:
    cmp word [speedx], 0
    je nomove 
    jl addtoleft 
    mov ax, [ballrightx] 
    add ax, [speedx] 
    mov [ballx], ax
    ret

nomove:
    ret 
      
addtoleft:
    mov ax, [ballleftx] 
    add ax, [speedx] 
    mov [ballx], ax    
    ret 

checkhit:
checkTHEplace:
    cmp word [speedy], 0 
    jg checkpadhit
    jl checkupperwall
    ret 

checkupperwall:
    cmp word [balltopy], 6          
    jbe upperWall
    cmp word [speedx], 0 
    jg checkrightwall 
    jl checkleftwall
    ret 

checkleftwall:
    cmp word [ballleftx], 6 
    jbe leftWall
    ret 

checkrightwall: 
    cmp word [ballrightx], 314       
    jae rightwall
    ret 

checkpadhit:
    cmp word [balldowny], 174    
    jae padhit
    cmp word [speedx], 0 
    jg checkrightwall 
    jl checkleftwall
    ret 

upperWall: 
    cmp word [speedy], 0 
    jl negate2 
    ret 
negate2: 
    mov word [note], 0e1fh 
    call Beep  
    neg word [speedy]   
    ret 

leftWall:
    mov word [wallbol], 3 
    call delball 
    mov ax, [balltempy] 
    mov [bally], ax 
    mov ax, 6    
    mov [ballx], ax
    mov al, 10
    call ball
    mov word [note], 0e1fh 
    call Beep  
    neg word [speedx]
    ret 

rightwall:
    mov word [wallbol], 3  
    call delball 
    mov ax, [balltempy] 
    mov [bally], ax 
    mov ax, 314    
    mov [ballx], ax
    mov al, 10
    call ball
    mov word [note], 0e1fh 
    call Beep   
    neg word [speedx]  
    ret 

padhit:
    cmp word [balldowny], 187  
    jae lost
    call delball 
    mov ax, [balltempx] 
    mov [ballx], ax 
    mov ax, 179 
    mov [bally], ax
    mov al, 10
    call ball
    mov cx, [padminx]  
    mov [x], cx 
    mov cx, [pady]  
    mov [y], cx
    call printboard
    call timeiskey
    mov word [note], 0d5ah
    call Beep  
    mov ax, [ballmiddlex] 
    mov bx, [padminx] 
    sub bx, 2 
    cmp ax, bx  
    jb lost 
    mov bx, [padmaxx] 
    add bx, 2    
    cmp ax, bx  
    ja lost 
    cmp word [padmov], 0 
    jz left2 
    cmp word [padmov], 1 
    je right2
    ret

lost: 
    mov ax, 1 
    mov [gameoverbol], ax 
    ret 

right2:
    mov ax, [padminx]  
    add ax, 22   
    cmp [ballmiddlex], ax    
    jb leftoftheright
    add ax, 4    
    cmp [ballmiddlex], ax 
    jb middleoftheright 
    add ax, 22  
    cmp [ballmiddlex], ax 
    jbe rightoftheright
    ret  

leftoftheright:
    mov ax, -8         
    mov [speedy], ax
    mov ax, 1       
    mov [speedx], ax 
    ret 

middleoftheright:
    mov ax, -4             
    mov [speedy], ax
    mov ax, 2       
    mov [speedx], ax 
    ret 

rightoftheright: 
    mov ax, -2    
    mov [speedy], ax
    mov ax, 6     
    mov [speedx], ax 
    ret  
    
left2: 
    mov ax, [padminx]    
    add ax, 22 
    cmp [ballmiddlex], ax 
    jb leftoftheleft  
    add ax, 4 
    cmp [ballmiddlex], ax 
    jb middleoftheleft  
    add ax, 22    
    cmp [ballmiddlex], ax
    jbe rightoftheleft 
    ret  

leftoftheleft:
    mov ax, -2    
    mov [speedy], ax
    mov ax, -6     
    mov [speedx], ax 
    ret 

middleoftheleft:
    mov ax, -4             
    mov [speedy], ax
    mov ax, -2       
    mov [speedx], ax 
    ret 

rightoftheleft: 
    mov ax, -8        
    mov [speedy], ax
    mov ax, -1        
    mov [speedx], ax 
    ret                           

delayproc:
    mov cx, 1 
    mov dx, 3dah
loop11:
    push cx
l1:
    in al, dx
    and al, 08h
    jnz l1
l2:
    in al, dx
    and al, 08h
    jz l2
    pop cx
    loop loop11
    ret

brickhit:
    cmp word [wallbol], 1 
    jae dontcheck
    cmp word [brickbol], 1 
    jae dontbrick  
    xor bx, bx 
    mov ah, 0dh 
    mov dx, 90 
    mov cx, [ballmiddlex]
    cmp word [balltopy], 14
    jbe lowercheck

checkbrokenbricks: 
    int 10h 
    cmp al, 0 
    jne nextcheck
    sub dx, 10 
    cmp dx, 0 
    jz bricksof 
    jmp checkbrokenbricks

dontcheck:
    dec word [wallbol] 
    ret 

dontbrick: 
    dec word [brickbol] 
    ret 

bricksof: 
    ret 

nextcheck: 
    add dx, 5    
    cmp word [balltopy], dx
    jbe posshit 
    ret 

posshit: 
    cmp word [speedy], 0
    jl lowercheck   
    jmp uppercheck

uppercheck: 
    mov dx, [balldowny]
    add dx, [speedy]
    jmp nextcheck101 

lowercheck: 
    mov dx, [balltopy]
    add dx, [speedy]

nextcheck101: 
    cmp word [speedx], 0
    jge rightercheck
    jmp leftercheck

leftercheck: 
    mov cx, [ballrightx] 
    cmp cx, 8 
    jbe finalcheck2 
    mov cx, [ballleftx]
    cmp cx, 8 
    jbe finalcheck2
    add cx, [speedx] 
    jmp finalcheck2 

rightercheck:
    mov cx, [ballleftx]
    cmp cx, 312 
    jae finalcheck2
    mov cx, [ballrightx]
    cmp cx, 312 
    jae finalcheck2
    add cx, [speedx]    

finalcheck2:
    int 10h 
    cmp al, 0 
    jne hit 
    ret 

hit:
    mov [savedcolor], al
    
    ; === SCORE INCREMENT ===

    add word [score], 10  ; Add 10 points per brick

    ; =======================

xsub:
    int 10h 
    dec cx 
    cmp [savedcolor], al 
    je xsub  
    add cx, 2 

ysub:
    int 10h 
    dec dx  
    cmp [savedcolor], al 
    je ysub 
    add dx, 2 
    dec cx 
    mov [x], cx 
    mov [y], dx
    mov al, 0 
    call cube
    cmp word [balltopy], 10 
    jbe check0 
    mov word [note], 0fdah
    call Beep
    neg word [speedx]
    neg word [speedy] 
    ret 

check0: 
    cmp word [speedy], 0 
    jl negate_brick
    ret 

negate_brick: 
    neg word [speedx] 
    neg word [speedy]  
    mov word [note], 0fdah
    call Beep
    ret 

vichecker:
    mov bx, 0 
    mov [x], bx 
    mov cx, 320  
xchecker:
    push cx 
    mov ax, [linecounter]
    mov bx, 10 
    mul bx 
    add ax, 10 
    mov cx, ax 
    mov dx, 0 
    mov ah, 0dh
      
ychecker: 
    push cx
    mov cx, [x]
    int 10h 
    cmp al, 0 
    je goodtogo
    pop cx 
    pop cx  
    ret 

goodtogo:
    inc dx  
    pop cx
    loop ychecker 
    inc word [x] 
    pop cx
    loop xchecker  
    mov word [gamewinbol], 1 
    mov word [brickbol], 2 
    ret 

keys:  
    cmp al, 1Fh
    je slow 
    cmp al, 21h
    je fast 
    cmp al, 50h
    je youaskedforit 
    mov word [keybol], 0
    cmp word [secounter], 10       
    je highspeed 
    ret 

youaskedforit:
    cmp word [timerspeed], 2 
    jne n0p 
    mov word [fastestball], 1  
    inc word [lifecounter]
    mov cx, 10
delayed99:
    push cx 
    call delayproc
    pop cx 
    loop delayed99  
    ret 

n0p:
    mov word [timerspeed], 3
    mov word [fastestball], 2
    ret 

slow:
    cmp word [slowbol], 1 
    jae decslow 
    inc word [timerspeed]
    mov word [slowbol], 2 
    ret  

decslow:
    dec word [slowbol] 
    ret 

fast: 
    cmp word [fasterbol], 1 
    jae decfast
    mov ax, [fastestball]       
    cmp word [timerspeed], ax       
    jbe nothighh
    mov word [speedbol], 1 
    dec word [timerspeed]
    mov word [fasterbol], 2 
nothighh: 
    ret  

decfast:
    dec word [fasterbol] 
    ret  

highspeed:
    mov word [secounter], 0
    cmp word [speedbol], 3  
    je nothigh
    cmp word [timerspeed], 3    
    jbe nothigh
    dec word [timerspeed] 
nothigh: 
    ret 

; === NEW SCORE PRINTER PROCEDURE ===
UpdateScoreDisplay:
    ; Set Cursor Position 
    mov ah, 2
    mov bh, 0
    mov dl, 69      ; Column 
    mov dh, 24      ; Row (Bottom)
    int 10h

    ; Print Number (Score)
    mov ax, [score]
    
    ; Convert AX to string
    mov bx, 10
    mov cx, 0
get_digits:
    mov dx, 0
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne get_digits

print_digits:
    pop dx
    add dl, 48
    mov ah, 2
    int 21h
    loop print_digits
    ret
