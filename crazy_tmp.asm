; Crazy by Enzo A Person
; This is a transcription of code writen in 
; TurboMacro Pro on a real Commodore 64.
; Source rewritten for an on PC assembler will be included at some point!

;--- REGISTERS ---
border = $d020
backgrou = $d021

joystick2 = $dc00
joystick1 = $dc01

raster = $d012
scrn = 1024
csrn = 55296
screenend = scrn+999

spritepointer1 = $07f8

spriteenable = $d015
spriteexexp = $d01d
spriteyexp = $d017
spriteprio = $d01b

spritex = $d000
msbx = $d010
spritey = $d001
spritec = $d027
s2ccollision = $d01f

mcse = $d01c
mcsc1 = $d025
mcsc2 = $d026

vincintflag = $d019

;--- GLOBAL VARIABLES ---

frametimer = $fc
;Counts each frame per 1 second (0-59)

;--- KERNAL FUNCTIONS ---

chrout = $ffd2
ireturn = $ea31

;--- CODE ---
	*= $1000
start	lda #147
	jsr chrout
	lda #142
	jsr chrout
restart jsr rinteruptsetup
	lda #0
	
	;Setup the screen and frametimer
	sta border
	sta backgrou
	sta frametimer

	lda #1
	jsr cscrnsetup
	jsr drawmap
	jsr displaydefualt
	jsr spritesetup
	jmp maingameloop

rinteruptsetup
	.block
	sei
	lda #%01111111
	sta $dc0d

	and $d011
	sta $d011

	sta $dc0d
	sta $dd0d

	lda #210
	sta $d012

	lda #<vicirq
	sta $0314
	lda #>vicirq
	sta $0315

	lda #%00000001
	sta $d01a

	cli
	rts
	.bend

cscrnsetup
	.block
	sta cscrn
	pha
	txa
	pha
	tya
	pha
	lda cscrnoffsets
	sta colorl +1
	lda cscrnoffsets+1
	sta colorl+2
	ldx #0
	ldy #0
	lda csrn
colorl
	sta cscrn,x
	inx
	cpx #200
	bcc colorl
	ldx #0
	iny
	iny
	lda cscrnoffsets,y
	sta colorl+1
	lda cscrnoffsets+1,y
	sta colorl+2
	lda cscrn
	cpy #10
	bcc colorl
	pla
	tay
	pla
	tax
	pla
	rts

	.bend

; Displays the Crazy:tm: logo
displaydefault
	.block
	ldx #0
loop	lda scrazy,x
	sta 1024,x
	inx
	cpx #5
	bne loop
	rts
	.bend

spritesetup
	pha
	lda #playerfront/$40
	sta spritepointer1
	lda #1
	sta mcsc1
	ora spriteenable
	and #1
	sta spriteenable
	lda #%11111100
	and msbx
	sta msbx
	lda #$01
	ora spriteprio
	sta spriteprio
	lda #$ff
	sta mcse
	lda #11
	sta spritec
	lda #170
	sta spritex
	lda #128
	sta spritey
	
	lda #skull/$40
	sta spritepointer1+1

	pla
	rts

waitframe
	.block
	lda #255
loop	cmp raster
	bne loop
exit	rts
	.bend

vicirq
	.block
	inc frametimer
	ldx frametimer
	;Reset frame timer
	cpx #61
	bne runfunc
	lda #0
	stx frametimer
runfunc
	jsr collision
	jsr animate
	dec vicintflag
	jmp ireturn
	.bend
collision
	.block
	;playerc
	lda s2ccollision
	sta ccheckstore
	lda #1
	sta killflag
	bit ccheckstore
	beq contchecks
	lda #0
	sta killflag
exit	rts
contchecks
	lda #2
	bot ccheckstore
	beq exit
	lda #%11111101
	and spriteenable
	sta spriteenable
	rts
	.bend

animate
	.block
	lda #0
	lda #16
	bit playercoord
	beq notmoving
	lda #15
	and playercoord
	cmp #15
	beq notmoving

framechk lda fps5,x
	 cmp #255
	 beq exit
compoffs cmp frametimer
	 beq ani
	 inx
	 jmp framechk

;Animate the character's legs
ani	 lda niafeet+1
	 cmp #$28
	 bne left
right    lda #$00
	 sta niafeet+1
	 lda #$a0
	 sta niafeet+2
	 rts
left     lda #$28
	 sta niafeet+1
	 lda #00
	 sta niafeet+2
	 rts
	 .bend

maingameloop
	.block
	jsr debug
	jsr checkjstick
	jsr waitframe
	jsr movecharacter
	jsr pskullchk
	jsr handleskulls
	lda killflag
	beq endgame
	jmp maingameloop
	.bend
endgame jmp restart

;Displays some variables onscreen as c64 characters
debug
	.block
	pha
	lda playerflags
	sta 1984
	lda playercoord
	sta 1985
	lda skullflags
	sta 1988
	lda spritex
	sta 1989
	lda spritey
	sta 1991
	lda frametimer
	sta 2023
end	pla
	rts
	.bend

movecharacter
	.block
	pha
	lda moveflag
	bne end
upc	lda #1
	bit playercoord
	bne downc
	dec spritey
downc   lda #2
	bit playercoord
	bne leftc
	inc spritey
leftc	lda #4
	bit playercoord
	bne rightc
	lda spritex
	sec
	sbc #1
	bcs lnoover
	pha
	jsr overflow
lnoover sta spritex
	jmp rightc

overflow sta spritex
	 lda #1
	 eor msbx
	 sta msbx
	 rts

rightc	lda #8
	bit playercoord
	bne end
	lda spritex
	clc
	adc #1
	bcc rnoover
	pha
	jsr overflow
	pla
rnoover sta spritex
end 	pla
	rts
	.bend

checkjstick
	.block
	pha
	lda #$e0
	and playercoord
	sta playercoord
	lda #1
	sta moveflag
buttonc	lda #16
	bit joystick2
	beq upc
	ora playercoord
	sta playercoord
	lda #0
	sta moveflag
upc	lda #1
	bit joystick2
	beq downc
	ora playercoord
	sta playercoord
downc 	lda #2
	bit joystick2
	beq leftc
	ora playercoord
	sta playercoord
leftc	lda #4
	bit joystick2
	beq leftc
	ora playercoord
	sta playercoord
leftc	lda #4
	bit joystick2
	beq rightc
	ora playercoord
	sta playercoord
rightc	lda #8
	bit joystick2
	beq exit
	ora playercoord
	sta playercoord
exit
	pla
	rts
	.bend

pskullchk
	.block
	pha
	lda #2
	bit spriteenable
	bne exit
	lda #16
	bit playercoord
	bne exit
	lda #15
	cmp playercoord
	beq exit
	lda #$fd
	and msbx
	sta msbx
	lda #1
	bit msbx
	beq msbxcaf
	lda #2
	ora msbx
	sta msbx
msbxcaf lda spritex
	sta spritex+2
	lda spritey
	sta spritey+2
	lda #2
	ora spriteenable
	sta spriteenable
	lda playercoord
	sta skullflags
exit	pla
	rts
	.bend

handleskulls
	.block
	pha
	lda #2
	bit spriteenable
	beq exit
	lda #$03
	bit skullflags
	beq vdespawnc
	lda #2
	bit skullflags
	bne upc
	inc spritey+2
	inc spritey+2
	jmp vdespawnc
upc	lda #1
	bit skullflags
	bne vdespawnc
	dec spritey+2
	dec spritey+2
vdespawnc
	lda spritey+2
	cmp #16
	bcs horizonalc
	and #$fd
	sta spriteenable
	jmp exit
horizonalc
	lda #4
	bit skullflags
	bne rightc
	lda spritex+2
	sec
	sbc #2
	bcs noover
	jsr overflow
	jmp exit
rightc 	lda #8
	bit skullflags
	bne exit
	lda spritex+2
	clc
	adc #2
	bcc noover
	jsr overflow
	pla
	rts

overflow sta sprite+2
	 lda #2
	 eor msbx
	 sta msbx
	 rts

noover 	sta spritex+2
exit 	pla
	rts
	.bend


drawmap
	.block
	pha
	txa
	pha
	lda scrnoffsets
	sta drawchr+1
	lda scrnoffsets+1
	sta drawchr+2
setlows lda rlookup
	sta draw8x1+1
sethigs lda rlookup+1
	sta draw8x1+2
	lda #0
	pha

drawingl lda #0
	 ldy #0
draw8x1  lda msection1,x
	 bit drawlooper
	 beq drawnon
	 lda #160
drawchr  sta scrn,y
drawnon  iny
	 lsr drawlooper
	 bcc draw8x1
	 clc
	 lda #$80
	 sta drawlooper
	 inx
	 cpx #25
	 bne draw8x1
	 pla
	 tax
	 inx
	 inx
	 lda scrnofsets,x
	 sta drawchr+1
	 lda scrnoffsets+1,x
	 sta drawchr+2
load1	 lda rlookup,x
	 sta draw8x1+1
loda2	 lda rlookup+1,x
	 sta draw8x1+2
	 cpx #10
	 beq exit
	 txa
	 pha
	 jmp drawing1
exit	 pla
	 tax
	 pla
	 rts
	.bend

;--- Variables ---

killflag .byte $00 ;0=not kill >1=kill
ccheckstore .byte $00

moveflag .byte $00 ;0=can move >1 = can't move

playerflags .byte %10000000
; bit 0 - 1=dead 0=not dead
; bit 7 - 1=debug 0= no debug

skullflags .byte $00
; stores directions same as player coord

playercoord .byte $1f
; 0000 0000
;    b rldu
;      |_____Player Movement Dir
bulletcoord .byte $00,$00,$00,$00
;y,highx,highy

drawlooper .byte %10000000

score .byte 0,0,0

;--- General Storage ---
;ONE TIME VARIABLES ONLY!!!
genstore .byte $00

;--- Strings ---
;crazy
scrazy
	.byte 3+128,18+128,1+128,26+128
	.bvte 25+128

;byte
sby	
	.byte 2+128,25+128

;enzo
senzo	.byte 5+128,14+128,26+128
	.byte 15+128

;--- Lookup Tables ---	
scrnoffsets ;For Drawing Screen
	.word scrn	 ;01-05 lines
	.word (scrn+200) ;06-10
	.word (scrn+400) ;11-15
	.word (scrn+600) ;16-20
	.word (scrn+800) ;21-25

csrnoffsets ;For coloring scrrn
	.word cscrn	 ;01-05 lines
	.word (cscrn+200) ;06-10
	.word (cscrn+400) ;11-15
	.word (cscrn+600) ;16-20
	.word (cscrn+800) ;21-25

;Animation Framerates
fps3	.byte 20,40,60,255
fps5	.byte 12,24,36,48,60,255

;--- GRAPHICS ---
	*= $3000

;player
playerfront
	.byte $00,$02,$80
	.byte $00,$02,$a0
	.byte $02,$aa,$a8
	.byte $2a,$aa,$aa
	.byte $aa,$aa,$aa
	.byte $aa,$aa,$aa
	.byte $0a,$aa,$aa
	.byte $2a,$a9,$aa
	.byte $2a,$99,$9a
	.byte $aa,$a9,$aa
	.byte $aa,$56,$56
	.byte $a2,$95,$5a
	.byte $02,$2a,$a2
	.byte $00,$25,$60
	.byte $00,$2a,$a0
	.byte $00,$95,$58
	.byte $00,$aa,$a8
	.byte $02,$95,$5a
	.byte $02,$aa,$aa
niafeet .byte $00,$28,$a0
	.byte $00,$00,$00
	.byte $00 

;Skull Right facing
skullr 	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00

	;Actual graphics start here
	.byte $00,$15,$00 
	.byte $00,$55,$40
	.byte $00,$45,$40
	.byte $00,$45,$40
	.byte $00,$15,$40
	.byte $00,$15,$40
	.byte $00,$55,$00
	.byte $00,$40,$00

	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00

;Skull Front facing
skullf	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00

	;Actual graphics start here
	.byte $00,$15,$00 
	.byte $00,$55,$40
	.byte $00,$44,$40
	.byte $00,$44,$40
	.byte $00,$51,$40
	.byte $00,$15,$40
	.byte $00,$11,$00
	.byte $00,$00,$00

	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00,$00,$00
	.byte $00

;--- SCREENS ---
room1	.word s1p1,s2p1,s3p1,s2pq,s5p1
room2	.word s3p1,s3p1,s3p1,s3p1,s3p1
room3	.word s1p1,s1p1,s3p1,s5p1,s5p1

rlookup	.word s1p1,s1p1,s3p1,s5p1,s5p1

;--- MAP SEEGMENTS ---
;Map segments are 40x5

msection1 ;Top of map
s1p1	.byte $ff,$ff,$00,$ff,$ff
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01

s1p2	.byte $ff,$ff,$ff,$ff,$ff
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01

msection2 ;2nd Middle piece of map
s2p1	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01

msection3 ;True middle of map
s3p1	.byte $00,$00,$00,$00,$00
	.byte $00,$00,$00,$00,$00
	.byte $00,$00,$00,$00,$00
	.byte $00,$00,$00,$00,$00
	.byte $00,$00,$00,$00,$00

msection4
msection5
s5p1	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $80,$00,$00,$00,$01
	.byte $ff,$ff,$00,$ff,$ff	
