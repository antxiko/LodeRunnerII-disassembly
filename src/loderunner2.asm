; ==========================================================================
; Lode Runner II - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x4004. Los doce bytes que
;   otros cartuchos dedican a CALL, DEVICE y BASIC son aqui programa
;   0x4000..0x4004  (4 bytes)
DATA_cabecera:
	defb 041h,042h,004h,040h	; 4000

; ======================================================================
; CODIGO 0x4004..0x4035  (49 bytes)
; ======================================================================


init:		; INIT: la BIOS salta aqui, y tambien la vuelta a empezar
	ld sp,0f000h		;4004   ; la pila, por debajo de las variables del sistema
	di			;4007
	im 1		;4008   ; las interrupciones, por 0x0038
	ld a,000h		;400a
	ld (0e9f4h),a		;400c   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call segunda_mitad		;400f   ; la segunda mitad del cartucho, a la pagina de 0x8000
	ld a,007h		;4012   ; mezclador: solo tono en la primera voz
	ld e,0beh		;4014
	call 00093h		;4016   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,001h		;4019   ; el tono, byte alto a cero
	ld e,000h		;401b
	call 00093h		;401d   ; BIOS WRTPSG - Writes data to PSG-register
	call 0013eh		;4020   ; BIOS RDVDP - Reads VDP status register | olvida la interrupcion que hubiera pendiente
	ld hl,04035h		;4023   ; los ocho registros del VDP
	ld bc,00800h		;4026
pon_registro:
	push bc			;4029
	ld b,(hl)			;402a
	call 00047h		;402b   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;402e
	inc c			;402f
	inc hl			;4030
	djnz pon_registro		;4031
	jr $+10		;4033   ; salta por encima de la tabla

; ----------------------------------------------------------------------
; DATOS registros_vdp: Los ocho registros del VDP, del 0 al 7
;   0x4035..0x403d  (8 bytes)
DATA_registros_vdp:
	defb 002h,082h,00eh,0ffh,003h,076h,003h,001h	; 4035  .....v..

; ======================================================================
; CODIGO 0x403d..0x4442  (1029 bytes)
; ======================================================================


borra_vram:
	xor a			;403d
	ld hl,00000h		;403e
	ld bc,04000h		;4041   ; los 16 KB
	call 00056h		;4044   ; BIOS FILVRM - Fills VRAM with value | toda la memoria de video
	jr borra_variables		;4047
casillas_en_orden:		; Cada casilla con su propio numero: la pantalla queda como un dibujo de puntos
	ld hl,03800h		;4049   ; la tabla de nombres
	ld c,003h		;404c   ; tres tercios
casillas_de_un_tercio:
	xor a			;404e
	ld b,a			;404f
una_casilla:
	call escribe_vram		;4050
	inc a			;4053   ; 0, 1, 2... hasta 255
	inc hl			;4054
	djnz una_casilla		;4055
	dec c			;4057
	jr nz,casillas_de_un_tercio		;4058
	ret			;405a
borra_variables:
	ld bc,00009h		;405b   ; 9 y 0: 2304 bytes, porque B empieza en cero
	ld hl,0e600h		;405e   ; los huecos abiertos: tiempo, fila y columna, hasta 27
	xor a			;4061
borra_una:
	ld (hl),a			;4062
	inc hl			;4063
	djnz borra_una		;4064
	dec c			;4066
	jr nz,borra_una		;4067
	ld a,0c8h		;4069   ; los tonos de salida de los seis sonidos
	ld (0e879h),a		;406b   ; tono del sonido de morir
	ld a,032h		;406e
	ld (0e87ah),a		;4070   ; tono del sonido del oro
	ld a,03ch		;4073
	ld (0e87bh),a		;4075   ; tono del sonido de cavar
	ld (0e87dh),a		;4078   ; tono del sonido de caer
	ld a,0ffh		;407b
	ld (0e87ch),a		;407d   ; tono del sonido de nivel hecho
	ld (0e87eh),a		;4080   ; tono del sonido de guardia atrapado
	xor a			;4083
	ld (0e86fh),a		;4084   ; sin sonido si no es cero
	ld (0e947h),a		;4087   ; 0 cinta, 0xFF memoria
	ld a,004h		;408a   ; una velocidad intermedia
	ld (0e861h),a		;408c   ; cuadros por paso: cuanto menos, mas rapido
	call mira_la_memoria		;408f   ; hay memoria de sobra para niveles?
	ld a,0c3h		;4092   ; el codigo de JP
	ld (0fd9ah),a		;4094   ; en el gancho de la interrupcion, H.KEYI
	ld hl,interrupcion		;4097   ; la rutina de cada cuadro
	ld (0fd9bh),hl		;409a
	call vdp_sin_avisos		;409d
	call esconde_sprites		;40a0   ; los sprites, escondidos
	ld b,014h		;40a3   ; veinte figuras de sprite
	ld hl,01800h		;40a5   ; donde van en la VRAM
	ld de,0772eh		;40a8
	call sube_figuras		;40ab
a_la_portada:
	ld hl,demostracion		;40ae   ; al acabar la espera, la demostracion
	jp pantalla_y_espera		;40b1   ; la pantalla de la licencia
demostracion:
	ld a,002h		;40b4   ; el nivel 2
	ld (0e866h),a		;40b6   ; nivel
	ld hl,a_la_portada		;40b9   ; al terminar, otra vez a la portada
	ld (0e93dh),hl		;40bc   ; adonde ir al acabar la demostracion
	ld hl,057a0h		;40bf   ; el guion: que tecla y hasta donde
	ld (0e93fh),hl		;40c2   ; el guion de la demostracion
	ld a,07bh		;40c5   ; empieza andando a la izquierda
	ld (0e8a1h),a		;40c7   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	jp juega_sola		;40ca
demostracion_ganada:
	ld a,(0e8a3h)		;40cd   ; el sonido de nivel hecho
	set 3,a		;40d0
	ld (0e8a3h),a		;40d2   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld bc,00000h		;40d5   ; cuenta los puntos del premio
premio_demostracion:
	ld de,00001h		;40d8   ; de uno en uno
	call suma_puntos		;40db   ; al marcador
	inc bc			;40de
	ld a,008h		;40df   ; 0x0898: 2200 puntos
	cp b			;40e1
	jr nz,premio_demostracion		;40e2
	ld a,098h		;40e4
	cp c			;40e6
	jr nz,premio_demostracion		;40e7
	ld b,03ch		;40e9   ; un segundo mas
espera_sonido:
	ld a,(0e8a3h)		;40eb   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	and a			;40ee   ; todavia suena
	jr nz,espera_sonido		;40ef
	halt			;40f1
	djnz espera_sonido		;40f2
	call vdp_sin_avisos		;40f4
	call cierra_en_espiral		;40f7   ; se cierra la pantalla en espiral
	ld hl,(0e93dh)		;40fa   ; adonde ir al acabar la demostracion
	jp (hl)			;40fd   ; a la portada
empieza_partida:
	xor a			;40fe   ; en silencio
	ld (0e8a3h),a		;40ff   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	halt			;4102
	call creditos		;4103   ; los creditos
	ld hl,00000h		;4106   ; puntos a cero
	ld (0e862h),hl		;4109   ; las cuatro cifras bajas de los puntos
	ld (0e864h),hl		;410c   ; las tres cifras altas de los puntos
	ld d,h			;410f
	ld e,l			;4110
	call suma_puntos		;4111   ; y al marcador
	ld hl,00001h		;4114   ; nivel 1
	ld (0e866h),hl		;4117   ; nivel
	xor a			;411a
	ld (0e8a3h),a		;411b   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld hl,00005h		;411e   ; cinco hombres
	ld (0e868h),hl		;4121   ; hombres que quedan
	ld bc,08201h		;4124   ; pantalla apagada mientras se pinta
	call 00047h		;4127   ; BIOS WRTVDP - Writes data in the VDP-register
	call borra_mapa_en_pantalla		;412a   ; pantalla en negro
empieza_nivel:
	ld b,07fh		;412d   ; 127 bytes de los huecos, a cero
	ld hl,0e600h		;412f   ; los huecos abiertos: tiempo, fila y columna, hasta 27
	xor a			;4132
borra_huecos:
	ld (hl),a			;4133
	inc hl			;4134
	djnz borra_huecos		;4135
	call pinta_puntos		;4137   ; el marcador
	call pinta_parte_de_abajo		;413a   ; la raya y los letreros de abajo
	call pinta_hombres_y_nivel		;413d   ; hombres y nivel
	call prepara_nivel		;4140   ; el mapa, los guardias y los sprites
	ld hl,mueve_jugador		;4143   ; las dos vueltas del bucle: despues de moverse...
	ld (0e94ch),hl		;4146   ; adonde volver despues de moverse
	ld hl,mueve_lo_demas		;4149   ; ...y despues de caer
	ld (0e94eh),hl		;414c   ; adonde volver despues de caer
	call abre_en_espiral		;414f   ; la pantalla se abre en espiral
	call copia_sprites		;4152   ; los sprites, por primera vez
	call vdp_con_avisos		;4155
espera_al_jugador:
	ld a,(0e8a4h)		;4158   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	set 1,a		;415b   ; el jugador parpadea hasta que se toca algo
	ld (0e8a4h),a		;415d   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
sigue_esperando:
	ld a,007h		;4160   ; ESC?
	call 00141h		;4162   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0fbh		;4165
	jp z,a_jugar		;4167
	ld a,0fbh		;416a   ; el valor de no tocar nada
	ld (0e910h),a		;416c   ; los cursores, con un cero en el que se aprieta
	call lee_mandos		;416f   ; lee los mandos
	ld a,(0e910h)		;4172   ; los cursores, con un cero en el que se aprieta
	cp 0fbh		;4175   ; todavia nada
	jr z,sigue_esperando		;4177
a_jugar:
	ld a,(0e8a4h)		;4179   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	res 1,a		;417c   ; deja de parpadear
	ld (0e8a4h),a		;417e   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	halt			;4181
bucle_partida:		; Una vuelta: jugador, guardias, huecos y choques
	ld a,(0e8a4h)		;4182   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	res 1,a		;4185   ; sin parpadeo
	ld (0e8a4h),a		;4187   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	ld a,007h		;418a   ; ESC: a los mandatos
	call 00141h		;418c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0fbh		;418f
	jp z,mandatos		;4191
sigue_la_partida:		; Tambien se vuelve aqui desde los mandatos
	ld a,(0e8aah)		;4194   ; por donde va la excavacion
	and a			;4197   ; cavando no se mueve
	jr nz,mueve_jugador		;4198
	call casilla_del_jugador		;419a   ; casilla y lo que asoma en ella
	jp cae_o_no		;419d   ; cae?
mueve_jugador:
	call lee_mandos		;41a0
	call mueve_o_cava		;41a3   ; anda, trepa o cava
mueve_lo_demas:
	call casillas_de_guardias		;41a6   ; en que casilla esta cada guardia
	call mueve_guardias		;41a9   ; los guardias
	call cierra_huecos		;41ac   ; los huecos que se cierran
	ld hl,(0e941h)		;41af   ; oro que queda
	ld de,00000h		;41b2
	and a			;41b5
	sbc hl,de		;41b6
	call z,salen_las_escaleras		;41b8   ; ninguno: salen las escaleras escondidas
	ld de,0ffffh		;41bb   ; ya habian salido?
	and a			;41be
	sbc hl,de		;41bf
	jp nz,pinta_y_espera		;41c1
	ld a,(0e802h)		;41c4   ; y hay que estar arriba del todo
	and a			;41c7
	jp nz,pinta_y_espera		;41c8
	ld a,(0e804h)		;41cb   ; casi al borde
	cp 006h		;41ce
	jp nc,pinta_y_espera		;41d0
	ld hl,(0e866h)		;41d3   ; nivel siguiente
	inc hl			;41d6
	ld a,05ah		;41d7   ; pasado el 90, otra vez el primero
	cp l			;41d9
	jr nc,nivel_siguiente		;41da
	ld hl,00001h		;41dc
nivel_siguiente:
	ld (0e866h),hl		;41df   ; nivel
	ld hl,(0e868h)		;41e2   ; un hombre mas por nivel
	inc hl			;41e5
	ld a,062h		;41e6   ; 99 como mucho
	cp l			;41e8
	jr nc,guarda_hombres		;41e9
	ld l,063h		;41eb
guarda_hombres:
	ld (0e868h),hl		;41ed   ; hombres que quedan
	ld a,(0e8a3h)		;41f0   ; el sonido de nivel hecho
	set 3,a		;41f3
	ld (0e8a3h),a		;41f5   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld bc,00000h		;41f8   ; los 2200 puntos, uno a uno
premio_nivel:
	ld de,00001h		;41fb
	call suma_puntos		;41fe
	ld a,(0e8a4h)		;4201   ; los sprites siguen vivos
	set 0,a		;4204
	ld (0e8a4h),a		;4206   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	inc bc			;4209
	ld a,008h		;420a   ; 0x0898
	cp b			;420c
	jr nz,premio_nivel		;420d
	ld a,098h		;420f
	cp c			;4211
	jr nz,premio_nivel		;4212
	xor a			;4214
	ld (0e8a3h),a		;4215   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	halt			;4218
	call cierra_en_espiral		;4219   ; se cierra en espiral
	jp empieza_nivel		;421c
sin_hombres:
	call pinta_hombres_y_nivel		;421f
	ld a,(0e8a4h)		;4222   ; sin sprites
	or 080h		;4225
	ld (0e8a4h),a		;4227   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	ld a,001h		;422a   ; el letrero empieza a girar
	ld (0e8a8h),a		;422c   ; 1 mientras gira el letrero final
	ld hl,05575h		;422f   ; por el primer dibujo
	ld (0e8e4h),hl		;4232   ; el paso siguiente del letrero
	ld a,009h		;4235   ; nueve vueltas
	ld (0e8e6h),a		;4237   ; vueltas que le quedan al letrero
espera_letrero:
	ld a,(0e8a8h)		;423a   ; 1 mientras gira el letrero final
	and a			;423d
	jr nz,espera_letrero		;423e
fin_del_letrero:
	call pantalla_de_record		;4240   ; la pantalla del record, solo si se jugaba en los niveles de fabrica
	ld b,004h		;4243   ; y otra espera larga, o hasta que se toque algo
	ld hl,00000h		;4245
espera_tecla:
	push bc			;4248
	push hl			;4249
	call toca_algo		;424a
	pop hl			;424d
	pop bc			;424e
	ld a,03fh		;424f   ; nada en el mando
	cp d			;4251
	jr nz,fin_de_partida		;4252
	ld a,0ffh		;4254   ; ni en el teclado
	cp e			;4256
	jr nz,fin_de_partida		;4257
gasta_tiempo:
	add iy,iy		;4259   ; sumas que no sirven: solo gastan tiempo
	add iy,iy		;425b
	add iy,iy		;425d
	add iy,iy		;425f
	dec hl			;4261
	ld a,l			;4262   ; hasta que HL sea cero
	and a			;4263
	jr nz,gasta_tiempo		;4264
	ld a,h			;4266
	and a			;4267
	jr nz,espera_tecla		;4268   ; y vuelta a mirar
	djnz espera_tecla		;426a
fin_de_partida:
	call de_fabrica		;426c
	cp 042h		;426f   ; de los niveles de fabrica, a la portada
	jp z,init		;4271
	call vdp_con_avisos		;4274
	jp empieza_partida		;4277   ; de los propios, otra partida
pinta_y_espera:
	ld a,(0e8a4h)		;427a   ; la interrupcion copiara los sprites
	set 0,a		;427d
	ld (0e8a4h),a		;427f   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
espera_pintado:
	ld a,(0e8a4h)		;4282   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	bit 0,a		;4285
	jr nz,espera_pintado		;4287
	jr mira_choques		;4289
otra_vuelta:
	jp bucle_partida		;428b
mira_choques:
	ld a,(0e8a9h)		;428e   ; 1 si lo han pillado
	and a			;4291
	jp nz,pillado		;4292   ; lo ha tapado un hueco al cerrarse
	ld hl,0e802h		;4295   ; fila del jugador
	ld e,(hl)			;4298
	inc hl			;4299
	ld d,(hl)			;429a
	call casilla_del_mapa		;429b   ; que hay en su casilla
	ld a,(hl)			;429e   ; lo que hay en ella
	cp 002h		;429f   ; ladrillo: enterrado
	jr z,pillado		;42a1
	ld a,(0e800h)		;42a3   ; Y del jugador, en puntos
	ld e,a			;42a6
	ld a,(0e801h)		;42a7   ; X del jugador
	ld d,a			;42aa
	ld a,(0e873h)		;42ab   ; el doble de los guardias que hay
	srl a		;42ae   ; cuantos guardias
	ld b,a			;42b0
	ld hl,0e810h		;42b1   ; Y y X de los guardias, en puntos
choque_con_guardia:
	ld c,(hl)			;42b4
	ld a,e			;42b5   ; Y del jugador
	and a			;42b6
	sbc a,c			;42b7   ; distancia en vertical
	cp 008h		;42b8   ; menos de ocho puntos
	jr c,mira_en_horizontal		;42ba
	ld a,c			;42bc
	sbc a,e			;42bd   ; o por el otro lado
	cp 008h		;42be
	jr c,mira_en_horizontal		;42c0
siguiente_guardia:
	inc hl			;42c2   ; Y y X de cada uno
	inc hl			;42c3
	djnz choque_con_guardia		;42c4
	jp otra_vuelta		;42c6   ; ninguno: sigue la partida
mira_en_horizontal:
	inc hl			;42c9
	ld c,(hl)			;42ca
	ld a,d			;42cb   ; X del jugador
	and a			;42cc
	sbc a,c			;42cd   ; distancia en horizontal
	cp 005h		;42ce   ; menos de cinco puntos
	jr c,pillado		;42d0
	ld a,c			;42d2
	sbc a,d			;42d3
	cp 005h		;42d4
	jr c,pillado		;42d6
no_lo_toca:
	dec hl			;42d8
	jp siguiente_guardia		;42d9
pillado:
	push hl			;42dc
	push bc			;42dd
	ld a,(0e873h)		;42de   ; el doble de los guardias que hay
	srl a		;42e1
	and a			;42e3   ; que numero de guardia era
	sbc a,b			;42e4
	ld hl,0e720h		;42e5   ; lo que falta para que reaparezca cada guardia
	ld c,a			;42e8
	ld b,000h		;42e9
	add hl,bc			;42eb
	ld a,(hl)			;42ec
	pop bc			;42ed
	pop hl			;42ee
	and a			;42ef
	jr nz,no_lo_toca		;42f0   ; uno que esta reapareciendo no mata
	xor a			;42f2
	ld (0e8a9h),a		;42f3   ; 1 si lo han pillado
	ld a,(0e8a3h)		;42f6   ; el sonido de morir
	set 0,a		;42f9
	ld (0e8a3h),a		;42fb   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld a,(0e861h)		;42fe   ; cuadros por paso: cuanto menos, mas rapido
	ld b,a			;4301
	ld a,03ch		;4302   ; todo se para: un paso cada 60 cuadros
	ld (0e861h),a		;4304   ; cuadros por paso: cuanto menos, mas rapido
	ld a,(0e8a4h)		;4307   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	set 0,a		;430a
	ld (0e8a4h),a		;430c   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
espera_pintado_2:
	ld a,(0e8a4h)		;430f   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	bit 0,a		;4312
	jr nz,espera_pintado_2		;4314
	ld a,b			;4316
	ld (0e861h),a		;4317   ; cuadros por paso: cuanto menos, mas rapido
espera_sonido_de_morir:
	ld a,(0e8a3h)		;431a   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	and a			;431d
	jr nz,espera_sonido_de_morir		;431e
	ld hl,0e868h		;4320   ; hombres que quedan
	dec (hl)			;4323   ; un hombre menos
	jp z,sin_hombres		;4324   ; era el ultimo
	call vdp_sin_avisos		;4327
	ld a,0d0h		;432a   ; sin sprites
	ld hl,03b00h		;432c
	call escribe_vram		;432f
	call cierra_en_espiral		;4332   ; se cierra en espiral
	jp empieza_nivel		;4335   ; y el nivel, desde el principio
interrupcion:		; En cada cuadro: sprites, marcador, sonido y letrero
	pop af			;4338   ; tira la vuelta a la BIOS: se sale directamente al juego
	call 0013eh		;4339   ; BIOS RDVDP - Reads VDP status register
	call vdp_sin_avisos		;433c   ; el VDP, sin avisos mientras se usa
	ld a,(0e8a4h)		;433f   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	bit 7,a		;4342   ; bit 7: sin sprites
	jr nz,mira_marcador		;4344
	call copia_sprites		;4346
mira_marcador:
	ld a,(0e8a4h)		;4349   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	bit 2,a		;434c   ; bit 2: sin marcador
	jr nz,sonido_y_letrero		;434e
	call pinta_puntos		;4350
sonido_y_letrero:
	call sonido		;4353
	call cuenta_de_tres		;4356   ; cuenta para el ritmo del sonido
	ld a,(0e8a8h)		;4359   ; 1 mientras gira el letrero final
	rrc a		;435c   ; el letrero de fin
	jr nc,cuenta_cuadros		;435e
	call gira_letrero		;4360
	ld hl,03b00h		;4363
	ld a,0d0h		;4366   ; y sin sprites
	call escribe_vram		;4368
cuenta_cuadros:
	ld a,(0e860h)		;436b   ; cuenta de cuadros
	inc a			;436e
	ld (0e860h),a		;436f   ; cuenta de cuadros
	ld a,(0e875h)		;4372   ; cuenta de seis cuadros del letrero
	inc a			;4375
	cp 006h		;4376   ; de cero a cinco
	jr c,sale_interrupcion		;4378
	xor a			;437a
sale_interrupcion:
	ld (0e875h),a		;437b   ; cuenta de seis cuadros del letrero
	call vdp_con_avisos		;437e
	pop ix		;4381   ; los registros que apilo la BIOS
	pop iy		;4383
	pop af			;4385
	pop bc			;4386
	pop de			;4387
	pop hl			;4388
	ex af,af'			;4389   ; y los alternativos
	exx			;438a
	pop af			;438b
	pop bc			;438c
	pop de			;438d
	pop hl			;438e
	ei			;438f
	ret			;4390
copia_sprites:		; Pasa las posiciones a la tabla de sprites cuando toca paso
	ld a,(0e87fh)		;4391   ; cuadros desde el ultimo paso
	inc a			;4394
	ld (0e87fh),a		;4395   ; cuadros desde el ultimo paso
	ld a,(0e8a4h)		;4398   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	bit 0,a		;439b   ; han movido ya todos?
	jp z,pinta_sprites		;439d
	ld a,(0e87fh)		;43a0   ; cuadros desde el ultimo paso
	ld b,a			;43a3
	ld a,(0e861h)		;43a4   ; cuadros por paso: cuanto menos, mas rapido
	cp b			;43a7   ; y ha pasado el tiempo de un paso
	jr nc,pinta_sprites		;43a8
	xor a			;43aa
	ld (0e87fh),a		;43ab   ; cuadros desde el ultimo paso
	ld a,(0e801h)		;43ae   ; X del jugador, en puntos
	sub 003h		;43b1   ; la figura es mas ancha que la casilla: tres puntos a la izquierda
	ld (0e80dh),a		;43b3   ; sprite del jugador: X
	ld a,(0e800h)		;43b6   ; Y del jugador, en puntos
	sub 006h		;43b9   ; y seis mas arriba
	ld (0e80ch),a		;43bb   ; sprite del jugador, listo para la pantalla: Y
	ld a,(0e806h)		;43be   ; figura del jugador
	ld (0e80eh),a		;43c1   ; sprite del jugador: figura
	ld b,005h		;43c4   ; los cinco guardias, igual
	push bc			;43c6   ; B hace falta otra vez para las figuras
	ld hl,0e810h		;43c7   ; Y y X de los guardias, en puntos
	ld de,0e84ch		;43ca   ; sprites de los guardias listos para la pantalla: Y y X
copia_guardia:
	ld a,(hl)			;43cd
	sub 006h		;43ce
	ld (de),a			;43d0
	inc hl			;43d1
	inc de			;43d2
	ld a,(hl)			;43d3
	sub 003h		;43d4
	ld (de),a			;43d6
	inc hl			;43d7
	inc de			;43d8
	djnz copia_guardia		;43d9
	pop bc			;43db
	ld hl,0e82eh		;43dc   ; y sus figuras
	ld de,0e856h		;43df   ; sprites de los guardias: figuras
copia_figura:
	ld a,(hl)			;43e2
	ld (de),a			;43e3
	inc hl			;43e4
	inc de			;43e5
	djnz copia_figura		;43e6
	ld a,(0e8a4h)		;43e8   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	res 0,a		;43eb   ; avisa de que ya esta copiado
	ld (0e8a4h),a		;43ed   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
pinta_sprites:
	ld hl,03b00h		;43f0   ; la tabla de sprites
	call 00053h		;43f3   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;43f6
	ld c,a			;43f9
	ld a,(0e8a4h)		;43fa   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	bit 1,a		;43fd   ; parpadeando?
	jr z,jugador_blanco		;43ff
	ld a,(0e860h)		;4401   ; cuenta de cuadros
	bit 3,a		;4404   ; ocho cuadros si y ocho no
	jr nz,jugador_blanco		;4406
	xor a			;4408   ; color cero: no se ve
	ld (0e80fh),a		;4409   ; sprite del jugador: color
	jr gira_el_orden		;440c
jugador_blanco:
	ld a,00fh		;440e   ; blanco
	ld (0e80fh),a		;4410   ; sprite del jugador: color
gira_el_orden:
	ld a,(0e8abh)		;4413   ; por que sprite se empieza a pintar
	add a,010h		;4416   ; cada cuadro empieza por otro sprite
	cp 02fh		;4418   ; asi, si hay mas de cuatro en una linea, se van turnando
	jr c,orden_de_sprites		;441a
	xor a			;441c
orden_de_sprites:
	ld (0e8abh),a		;441d   ; por que sprite se empieza a pintar
	ld de,04442h		;4420   ; la lista de donde sale cada byte
	ld l,a			;4423
	ld h,000h		;4424
	add hl,de			;4426
	ld e,006h		;4427   ; seis sprites
pinta_sprite:
	push de			;4429
	ld b,004h		;442a   ; cuatro bytes cada uno
pinta_byte_de_sprite:
	ld e,(hl)			;442c
	ld a,e			;442d
	and a			;442e
	jr nz,escribe_byte		;442f   ; se ha acabado la lista
	ld hl,04442h		;4431   ; vuelve al principio
	ld e,(hl)			;4434
escribe_byte:
	inc hl			;4435   ; el byte alto de la direccion
	ld d,(hl)			;4436
	ld a,(de)			;4437   ; el dato
	out (c),a		;4438   ; al VDP
	inc hl			;443a
	djnz pinta_byte_de_sprite		;443b
	pop de			;443d
	dec e			;443e   ; el sprite siguiente
	jr nz,pinta_sprite		;443f
	ret			;4441

; ----------------------------------------------------------------------
; DATOS orden_de_los_sprites: De donde sale cada byte de los seis sprites: Y,
;   X, figura y color. El cero final vuelve al principio
;   0x4442..0x4474  (50 bytes)
DATA_orden_de_los_sprites:
	defb 00ch,0e8h,00dh,0e8h,00eh,0e8h,00fh,0e8h,04ch,0e8h,04dh,0e8h,056h,0e8h,05bh,0e8h	; 4442  ........L.M.V.[.
	defb 04eh,0e8h,04fh,0e8h,057h,0e8h,05ch,0e8h,050h,0e8h,051h,0e8h,058h,0e8h,05dh,0e8h	; 4452  N.O.W.\.P.Q.X.].
	defb 052h,0e8h,053h,0e8h,059h,0e8h,05eh,0e8h,054h,0e8h,055h,0e8h,05ah,0e8h,05fh,0e8h	; 4462  R.S.Y.^.T.U.Z._.
	defb 000h,000h	; 4472

; ======================================================================
; CODIGO 0x4474..0x4a83  (1551 bytes)
; ======================================================================


mueve_o_cava:
	xor a			;4474
	ld (0e91bh),a		;4475   ; 1 si hay un guardia justo debajo
	ld a,(0e8a0h)		;4478   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	bit 0,a		;447b   ; cavar a la derecha
	jr z,cava_izquierda_o_anda		;447d
	call cava_a_la_derecha		;447f
	ret			;4482
cava_izquierda_o_anda:
	bit 1,a		;4483   ; cavar a la izquierda
	jr z,anda		;4485
	call cava_a_la_izquierda		;4487
	ret			;448a
anda:
	ld a,(0e8a1h)		;448b   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	cp 03fh		;448e   ; el mando esta quieto?
	jr z,con_el_teclado		;4490
	ld a,(0e8a1h)		;4492   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	bit 0,a		;4495   ; arriba
	jr nz,mando_izquierda		;4497
	call sube		;4499   ; sube
mando_izquierda:
	ld a,(0e8a1h)		;449c   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	bit 2,a		;449f   ; izquierda
	jr nz,mando_derecha		;44a1
	call izquierda		;44a3
mando_derecha:
	ld a,(0e8a1h)		;44a6   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	bit 3,a		;44a9   ; derecha
	jr nz,mando_abajo		;44ab
	call derecha		;44ad
mando_abajo:
	ld a,(0e8a1h)		;44b0   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	bit 1,a		;44b3   ; abajo
	jr nz,fin_mando		;44b5
	call baja		;44b7
fin_mando:
	ret			;44ba
con_el_teclado:
	ld a,(0e910h)		;44bb   ; los cursores, con un cero en el que se aprieta
	bit 5,a		;44be   ; arriba
	jr nz,tecla_derecha		;44c0
	call sube		;44c2
tecla_derecha:
	ld a,(0e910h)		;44c5   ; los cursores, con un cero en el que se aprieta
	bit 7,a		;44c8   ; derecha
	jr nz,tecla_izquierda		;44ca
	call derecha		;44cc
tecla_izquierda:
	ld a,(0e910h)		;44cf   ; los cursores, con un cero en el que se aprieta
	bit 4,a		;44d2   ; izquierda
	jr nz,tecla_abajo		;44d4
	call izquierda		;44d6
	ret			;44d9
tecla_abajo:
	ld a,(0e910h)		;44da   ; los cursores, con un cero en el que se aprieta
	bit 6,a		;44dd   ; abajo
	jr nz,fin_teclado		;44df
	call baja		;44e1
fin_teclado:
	ret			;44e4
sube:
	ld a,(0e804h)		;44e5   ; lo que asoma el jugador hacia abajo en su fila, de 0 a 9
	cp 005h		;44e8   ; centrado en su casilla?
	jr nz,sube_un_paso		;44ea
	ld a,(0e803h)		;44ec   ; columna del jugador
	ld d,a			;44ef
	ld a,(0e802h)		;44f0   ; fila del jugador
	dec a			;44f3   ; la de encima
	ld e,a			;44f4
	call casilla_del_mapa		;44f5
	ld a,(hl)			;44f8   ; lo que hay en ella
	cp 002h		;44f9   ; ladrillo
	jr z,no_se_mueve		;44fb
	cp 003h		;44fd   ; piedra
	jr z,no_se_mueve		;44ff
	cp 001h		;4501   ; ladrillo falso
	jr z,no_se_mueve		;4503
	inc e			;4505   ; arriba del todo
	xor a			;4506
	cp e			;4507
	jr z,no_se_mueve		;4508
	ld de,00020h		;450a
	add hl,de			;450d   ; la suya
	ld a,(hl)			;450e   ; lo que hay en ella
	cp 007h		;450f   ; hay oro?
	call z,coge_oro		;4511   ; lo coge
	cp 005h		;4514   ; para subir hace falta una escalera
	jr nz,no_se_mueve		;4516
	call centra_columna_jugador		;4518   ; se centra en ella
sube_un_paso:
	ld a,(0e910h)		;451b   ; los cursores, con un cero en el que se aprieta
	or 090h		;451e   ; anula el ir de lado, para que la tecla no se quede
	ld (0e910h),a		;4520   ; los cursores, con un cero en el que se aprieta
	ld a,(0e8a1h)		;4523   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	or 00ch		;4526   ; y en el mando
	ld (0e8a1h),a		;4528   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	ld hl,0e800h		;452b   ; Y del jugador, en puntos
	dec (hl)			;452e   ; dos puntos arriba
	dec (hl)			;452f
figura_de_trepar:
	ld hl,0e807h		;4530   ; figura de trepar que toca
	ld a,004h		;4533   ; la figura siguiente
	add a,(hl)			;4535
	ld (hl),a			;4536
	cp 044h		;4537   ; tras la tercera, la primera
	jr nz,pon_figura_de_trepar		;4539
	ld a,038h		;453b
	ld (0e807h),a		;453d   ; figura de trepar que toca
pon_figura_de_trepar:
	ld a,(0e807h)		;4540   ; figura de trepar que toca
	ld (0e806h),a		;4543   ; figura del jugador
no_se_mueve:
	ret			;4546
baja:
	ld a,(0e804h)		;4547   ; lo que asoma el jugador hacia abajo en su fila, de 0 a 9
	cp 005h		;454a
	jr c,baja_un_paso		;454c
	ld a,(0e803h)		;454e   ; columna del jugador
	ld d,a			;4551
	ld a,(0e802h)		;4552   ; fila del jugador
	ld e,a			;4555
	inc e			;4556   ; la de debajo
	call casilla_del_mapa		;4557
	ld a,(hl)			;455a   ; lo que hay en ella
	cp 002h		;455b   ; ladrillo
	jr z,no_se_mueve		;455d
	cp 003h		;455f   ; piedra
	jr z,no_se_mueve		;4561
	dec e			;4563
	ld a,e			;4564
	cp 00fh		;4565   ; abajo del todo
	jr z,no_se_mueve		;4567
	ld de,00020h		;4569
	and a			;456c   ; la suya
	sbc hl,de		;456d
	ld a,(hl)			;456f   ; lo que hay en ella
	cp 004h		;4570   ; en una cuerda
	jr nz,baja_un_paso		;4572
	ld a,003h		;4574   ; se suelta: tres pasos sin agarrarse
	ld (0e8a6h),a		;4576   ; pasos que faltan para volver a agarrarse a una cuerda
baja_un_paso:
	call centra_columna_jugador		;4579   ; centrado en la columna
	ld hl,0e800h		;457c   ; Y del jugador, en puntos
	inc (hl)			;457f   ; dos puntos abajo
	inc (hl)			;4580
	jp figura_de_trepar		;4581
hay_guardia_debajo:
	ld a,(0e802h)		;4584   ; fila del jugador
	ld e,a			;4587
	inc e			;4588   ; la casilla de debajo
	ld a,(0e803h)		;4589   ; columna del jugador
	ld d,a			;458c
	ld a,(0e873h)		;458d   ; el doble de los guardias que hay
	srl a		;4590   ; cuantos guardias
	ld b,a			;4592
	ld hl,0e81bh		;4593   ; fila y columna de los guardias
mira_columna_guardia:
	ld a,(hl)			;4596
	cp d			;4597
	jr z,mira_fila_guardia		;4598
otro_guardia:
	inc hl			;459a
	inc hl			;459b
	djnz mira_columna_guardia		;459c
	ret			;459e
mira_fila_guardia:
	dec hl			;459f
	ld a,(hl)			;45a0
	inc hl			;45a1
	cp e			;45a2
	jr nz,otro_guardia		;45a3
	ld a,001h		;45a5   ; lo hay: hara de suelo
	ld (0e91bh),a		;45a7   ; 1 si hay un guardia justo debajo
	ret			;45aa
derecha:
	call hay_guardia_debajo		;45ab
	ld a,(0e803h)		;45ae   ; donde esta
	ld d,a			;45b1
	ld a,(0e805h)		;45b2   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 005h		;45b5   ; mas alla de la mitad cuenta la siguiente
	jr c,derecha_casilla		;45b7
	inc d			;45b9
derecha_casilla:
	ld a,(0e802h)		;45ba   ; fila del jugador
	ld e,a			;45bd
	call casilla_del_mapa		;45be
	ld a,(0e805h)		;45c1   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 003h		;45c4   ; en el centro justo se mira la de al lado
	jr nz,derecha_un_paso		;45c6
	ld a,(0e805h)		;45c8   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 006h		;45cb
	jr nc,mira_la_derecha		;45cd
	ld a,(hl)			;45cf   ; lo que hay en ella
	cp 007h		;45d0   ; oro
	call z,coge_oro		;45d2
mira_la_derecha:
	inc hl			;45d5
	ld a,(hl)			;45d6   ; lo que hay en ella
	cp 001h		;45d7   ; ladrillo falso
	jr z,fin_derecha		;45d9
	cp 002h		;45db   ; ladrillo
	jr z,fin_derecha		;45dd
	cp 003h		;45df   ; piedra
	jr z,fin_derecha		;45e1
	cp 004h		;45e3   ; cuerda
	jr z,va_por_cuerda		;45e5
	ld a,001h		;45e7
	jr guarda_si_anda		;45e9
va_por_cuerda:
	xor a			;45eb
guarda_si_anda:
	ld (0e8a5h),a		;45ec   ; 1 si anda, 0 si va por la cuerda
	ld a,(0e803h)		;45ef   ; columna del jugador
	cp 01dh		;45f2   ; el borde del mapa
	jr z,fin_derecha		;45f4
	call centra_fila_jugador		;45f6   ; se centra en la fila
derecha_un_paso:
	ld a,(0e910h)		;45f9   ; los cursores, con un cero en el que se aprieta
	or 040h		;45fc   ; anula el bajar
	ld (0e910h),a		;45fe   ; los cursores, con un cero en el que se aprieta
	ld a,(0e8a1h)		;4601   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	or 002h		;4604
	ld (0e8a1h),a		;4606   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	xor a			;4609
	ld (0e8a6h),a		;460a   ; pasos que faltan para volver a agarrarse a una cuerda
	ld hl,0e801h		;460d   ; X del jugador, en puntos
	inc (hl)			;4610   ; dos puntos a la derecha
	inc (hl)			;4611
	ld a,(0e8a5h)		;4612   ; 1 si anda, 0 si va por la cuerda
	and a			;4615
	jr z,cuerda_derecha		;4616
	ld hl,0e808h		;4618   ; figura de andar a la derecha que toca
	ld a,004h		;461b   ; la figura siguiente
	add a,(hl)			;461d
	ld (hl),a			;461e
	cp 014h		;461f   ; tras la tercera, la primera
	jr nz,pon_figura_1		;4621
	ld a,008h		;4623
	ld (hl),a			;4625
pon_figura_1:
	jr pon_figura_2		;4626
cuerda_derecha:
	ld hl,0e80ah		;4628   ; figura de la cuerda a la derecha que toca
	ld a,004h		;462b   ; la figura siguiente
	add a,(hl)			;462d
	ld (hl),a			;462e
	cp 02ch		;462f   ; tras la tercera, la primera
	jr nz,pon_figura_2		;4631
	ld a,020h		;4633
	ld (hl),a			;4635
pon_figura_2:
	ld (0e806h),a		;4636   ; figura del jugador
fin_derecha:
	ret			;4639
izquierda:
	call hay_guardia_debajo		;463a
	ld a,(0e803h)		;463d   ; donde esta
	ld d,a			;4640
	ld a,(0e802h)		;4641   ; fila del jugador
	ld e,a			;4644
	call casilla_del_mapa		;4645
	ld a,(0e805h)		;4648   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 003h		;464b   ; en el centro justo se mira la de al lado
	jr nz,izquierda_un_paso		;464d
	ld a,(hl)			;464f   ; lo que hay en ella
	cp 007h		;4650   ; oro
	call z,coge_oro		;4652
	dec hl			;4655
	ld a,(hl)			;4656   ; lo que hay en ella
	cp 001h		;4657   ; ladrillo falso
	jr z,fin_izquierda		;4659
	cp 002h		;465b   ; ladrillo
	jr z,fin_izquierda		;465d
	cp 003h		;465f   ; piedra
	jr z,fin_izquierda		;4661
	cp 004h		;4663   ; cuerda
	jr z,va_por_cuerda_izq		;4665
	ld a,001h		;4667
	jr guarda_si_anda_izq		;4669
va_por_cuerda_izq:
	xor a			;466b
guarda_si_anda_izq:
	ld (0e8a5h),a		;466c   ; 1 si anda, 0 si va por la cuerda
	ld a,(0e803h)		;466f   ; columna del jugador
	cp 002h		;4672   ; el borde del mapa
	jr z,fin_izquierda		;4674
	call centra_fila_jugador		;4676   ; se centra en la fila
izquierda_un_paso:
	ld a,(0e910h)		;4679   ; los cursores, con un cero en el que se aprieta
	or 040h		;467c   ; anula el bajar
	ld (0e910h),a		;467e   ; los cursores, con un cero en el que se aprieta
	ld a,(0e8a1h)		;4681   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	or 002h		;4684
	ld (0e8a1h),a		;4686   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	xor a			;4689
	ld (0e8a6h),a		;468a   ; pasos que faltan para volver a agarrarse a una cuerda
	ld hl,0e801h		;468d   ; X del jugador, en puntos
	dec (hl)			;4690   ; dos puntos a la izquierda
	dec (hl)			;4691
	ld a,(0e8a5h)		;4692   ; 1 si anda, 0 si va por la cuerda
	and a			;4695
	jr z,cuerda_izquierda		;4696
	ld hl,0e809h		;4698   ; figura de andar a la izquierda que toca
	ld a,004h		;469b   ; la figura siguiente
	add a,(hl)			;469d
	ld (hl),a			;469e
	cp 020h		;469f   ; tras la tercera, la primera
	jr nz,pon_figura_3		;46a1
	ld a,014h		;46a3
	ld (hl),a			;46a5
pon_figura_3:
	jr pon_figura_4		;46a6
cuerda_izquierda:
	ld hl,0e80bh		;46a8   ; figura de la cuerda a la izquierda que toca
	ld a,004h		;46ab   ; la figura siguiente
	add a,(hl)			;46ad
	ld (hl),a			;46ae
	cp 038h		;46af   ; tras la tercera, la primera
	jr nz,pon_figura_4		;46b1
	ld a,02ch		;46b3
	ld (hl),a			;46b5
pon_figura_4:
	ld (0e806h),a		;46b6   ; figura del jugador
fin_izquierda:
	ret			;46b9
cae_o_no:		; Si no hay nada debajo, cae dos puntos y no obedece
	ld a,(0e91bh)		;46ba   ; 1 si hay un guardia justo debajo
	and a			;46bd
	jp nz,no_cae		;46be   ; un guardia debajo lo sostiene
	ld a,(0e801h)		;46c1   ; X del jugador, en puntos
	sub 002h		;46c4   ; y tambien si esta de pie encima de uno
	ld d,a			;46c6
	ld a,(0e800h)		;46c7   ; Y del jugador, en puntos
	ld e,a			;46ca
	ld hl,0e811h		;46cb   ; Y y X de los guardias, en puntos
	ld b,005h		;46ce
sobre_guardia:
	ld c,(hl)			;46d0
	ld a,d			;46d1
	and a			;46d2
	sbc a,c			;46d3   ; distancia en horizontal
	cp 006h		;46d4
	jr c,sobre_guardia_alto		;46d6
	ld a,c			;46d8
	sbc a,d			;46d9
	cp 008h		;46da
	jr c,sobre_guardia_alto		;46dc
otro_guardia_de_suelo:
	inc hl			;46de
	inc hl			;46df
	djnz sobre_guardia		;46e0
	jr que_pisa		;46e2
sobre_guardia_alto:
	dec hl			;46e4
	ld a,(hl)			;46e5
	and a			;46e6
	sbc a,e			;46e7
	cp 00ch		;46e8   ; y no mas de doce puntos por debajo
	jp c,no_cae		;46ea
	inc hl			;46ed
	jr otro_guardia_de_suelo		;46ee
que_pisa:
	ld a,(0e802h)		;46f0   ; fila del jugador
	ld e,a			;46f3
	ld a,(0e803h)		;46f4   ; columna del jugador
	ld d,a			;46f7
	ld a,(0e805h)		;46f8   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 005h		;46fb   ; entre dos columnas: mira tambien la otra
	jr c,mira_su_casilla		;46fd
	inc d			;46ff   ; la de abajo a la derecha
	inc e			;4700
	call casilla_del_mapa		;4701
	ld a,(hl)			;4704   ; lo que hay en ella
	dec e			;4705
	and a			;4706   ; nada
	jr z,se_queda_en_su_columna		;4707
	cp 001h		;4709   ; ladrillo falso
	jr z,se_queda_en_su_columna		;470b
	cp 004h		;470d   ; cuerda
	jr z,se_queda_en_su_columna		;470f
	cp 007h		;4711   ; oro
	jr z,se_queda_en_su_columna		;4713
	cp 0ffh		;4715   ; hueco abierto
	jr nz,mira_su_casilla		;4717
se_queda_en_su_columna:
	dec d			;4719
mira_su_casilla:
	call casilla_del_mapa		;471a
	ld a,(hl)			;471d   ; lo que hay en ella
	and a			;471e   ; nada
	jr z,a_media_casilla		;471f
	ld b,a			;4721
	ld a,(0e804h)		;4722   ; lo que asoma el jugador hacia abajo en su fila, de 0 a 9
	cp 003h		;4725   ; al pasar por la mitad de la casilla
	jr nc,puede_caer_por_ella		;4727
	ld a,b			;4729
	cp 007h		;472a   ; cayendo tambien se coge el oro
	call z,coge_oro		;472c   ; lo coge
puede_caer_por_ella:
	ld a,b			;472f   ; lo que haya en su casilla
	cp 007h		;4730   ; oro: por ahi se cae
	jr z,a_media_casilla		;4732
	cp 004h		;4734   ; cuerda: puede que si
	jr z,a_media_casilla		;4736
	cp 0ffh		;4738   ; un hueco abierto
	jr z,a_media_casilla		;473a
	cp 001h		;473c   ; ladrillo falso
	jr nz,mira_lo_de_debajo		;473e
a_media_casilla:
	ld a,(0e804h)		;4740   ; lo que asoma el jugador hacia abajo en su fila, de 0 a 9
	cp 005h		;4743   ; todavia dentro de la casilla
	jr c,cae		;4745
mira_lo_de_debajo:
	push hl			;4747
	ld de,00020h		;4748
	add hl,de			;474b   ; la de debajo
	ld a,(hl)			;474c   ; lo que hay en ella
	pop hl			;474d
	cp 002h		;474e   ; ladrillo
	jr z,no_cae		;4750
	cp 003h		;4752   ; piedra
	jr z,no_cae		;4754
	cp 005h		;4756   ; escalera
	jr z,no_cae		;4758
	ld a,(hl)			;475a
	cp 005h		;475b
	jr z,no_cae		;475d
	cp 004h		;475f
	jr nz,es_el_fondo		;4761
	ld b,a			;4763
	ld a,(0e8a6h)		;4764   ; pasos que faltan para volver a agarrarse a una cuerda
	and a			;4767   ; acaba de soltarse de la cuerda?
	jr z,no_cae		;4768
	ld a,b			;476a
es_el_fondo:
	ld a,(0e802h)		;476b   ; fila del jugador
	cp 00fh		;476e   ; la ultima fila siempre sostiene
	jr z,no_cae		;4770
cae:
	ld a,(0e8a7h)		;4772   ; 1 si esta cayendo
	and a			;4775
	jr nz,cae_un_paso		;4776
	ld a,(0e8a3h)		;4778   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	set 4,a		;477b   ; el sonido de caer
	ld (0e8a3h),a		;477d   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld a,001h		;4780
	ld (0e8a7h),a		;4782   ; 1 si esta cayendo
cae_un_paso:
	call centra_columna_jugador		;4785   ; cae derecho por el centro de la columna
	ld hl,0e800h		;4788   ; Y del jugador, en puntos
	inc (hl)			;478b   ; dos puntos abajo
	inc (hl)			;478c
	ld a,(0e8a6h)		;478d   ; pasos que faltan para volver a agarrarse a una cuerda
	and a			;4790
	jr z,figura_de_caer		;4791
	dec a			;4793   ; un paso menos para poder agarrarse
	ld (0e8a6h),a		;4794   ; pasos que faltan para volver a agarrarse a una cuerda
figura_de_caer:
	ld a,044h		;4797   ; la figura con los brazos en alto
	ld (0e806h),a		;4799   ; figura del jugador
	call casilla_del_jugador		;479c
	ld hl,(0e94eh)		;479f   ; adonde volver despues de caer
	jp (hl)			;47a2   ; a mover lo demas, sin leer el mando
no_cae:
	ld a,(0e8a7h)		;47a3   ; 1 si esta cayendo
	and a			;47a6
	jr z,obedece		;47a7
	xor a			;47a9
	ld (0e8a7h),a		;47aa   ; 1 si esta cayendo
	ld a,(0e8a3h)		;47ad   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	res 4,a		;47b0   ; se calla el sonido de caer
	ld (0e8a3h),a		;47b2   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
obedece:
	ld hl,(0e94ch)		;47b5   ; adonde volver despues de moverse
	jp (hl)			;47b8   ; a leer el mando
cava_a_la_derecha:
	ld a,(0e8aah)		;47b9   ; por donde va la excavacion
	and a			;47bc
	jr nz,sigue_cavando_dcha		;47bd   ; ya habia empezado
	ld a,(0e803h)		;47bf   ; columna del jugador
	ld d,a			;47c2
	inc d			;47c3   ; al lado tiene que estar vacio
	ld a,(0e802h)		;47c4   ; fila del jugador
	ld e,a			;47c7
	call casilla_del_mapa		;47c8   ; la casilla de su derecha
	ld a,(hl)			;47cb   ; lo que hay en ella
	and a			;47cc   ; nada
	jr z,cava_dcha_apoyo		;47cd
	cp 0ffh		;47cf   ; hueco abierto
	jr nz,deja_de_cavar_dcha		;47d1
cava_dcha_apoyo:
	ld a,(0e805h)		;47d3   ; cuanto asoma
	cp 005h		;47d6   ; asoma a la otra casilla?
	jr c,cava_dcha_suelo		;47d8
	dec hl			;47da
	ld a,(hl)			;47db   ; lo que hay en ella
	cp 005h		;47dc   ; al lado, una escalera o una cuerda no estorban
	jr z,cava_dcha_suelo		;47de
	cp 004h		;47e0   ; cuerda
	jr z,cava_dcha_suelo		;47e2
	inc e			;47e4
	call casilla_del_mapa		;47e5   ; la fila de debajo
	dec hl			;47e8
	ld a,(hl)			;47e9   ; lo que hay en ella
	cp 002h		;47ea   ; ladrillo
	jr z,cava_dcha_vuelve		;47ec
	cp 003h		;47ee   ; piedra
	jr nz,deja_de_cavar_dcha		;47f0
cava_dcha_vuelve:
	dec e			;47f2
	dec hl			;47f3
cava_dcha_suelo:
	inc e			;47f4
	call casilla_del_mapa		;47f5
	ld a,(hl)			;47f8   ; lo que hay en ella
	cp 002h		;47f9   ; y debajo del hueco, un ladrillo de verdad
	jr nz,deja_de_cavar_dcha		;47fb
	dec d			;47fd
	dec e			;47fe
	ld a,d			;47ff
	ld (0e803h),a		;4800   ; columna del jugador
	ld a,e			;4803
	ld (0e802h),a		;4804   ; fila del jugador
	call centra_columna_jugador		;4807   ; se coloca justo en su casilla
sigue_cavando_dcha:
	call guardia_a_la_derecha		;480a   ; hay un guardia encima?
	ld a,(0e943h)		;480d   ; 1 si un guardia ha tapado la excavacion
	and a			;4810
	jp nz,excavacion_tapada		;4811   ; entonces se deja a medias
	call centra_fila_jugador		;4814
	ld a,(0e803h)		;4817   ; columna del jugador
	ld d,a			;481a
	ld a,(0e802h)		;481b   ; fila del jugador
	ld e,a			;481e
	ld hl,0e8aah		;481f   ; por donde va la excavacion
	inc (hl)			;4822   ; un paso mas
	ld a,04ch		;4823   ; el jugador mirando a la derecha con el soplete
	ld (0e806h),a		;4825   ; figura del jugador
	ld a,(hl)			;4828
	cp 001h		;4829   ; paso 1: guarda el ladrillo y dibuja el primer golpe
	jr z,cava_dcha_1		;482b
	cp 003h		;482d   ; pasos 3, 5 y 7: los siguientes
	jr z,cava_dcha_3		;482f
	cp 005h		;4831
	jr z,cava_dcha_5		;4833
	cp 007h		;4835
	jr z,cava_dcha_7		;4837
	cp 009h		;4839   ; paso 9: hueco abierto
	jr z,cava_dcha_9		;483b
	jr fin_cava_dcha		;483d
deja_de_cavar_dcha:
	ld a,(0e8a0h)		;483f   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	res 0,a		;4842   ; fuera el aviso
	ld (0e8a0h),a		;4844   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
fin_cava_dcha:
	ret			;4847
cava_dcha_1:
	inc d			;4848   ; la columna de la derecha
	call casilla_del_mapa		;4849
	ld a,(hl)			;484c   ; lo que hay en ella
	ld (0f000h),a		;484d   ; lo que habia, para luego
	call vdp_sin_avisos		;4850   ; el VDP, sin avisos
	ld a,025h		;4853   ; el fogonazo
	call pinta		;4855
	inc e			;4858   ; la fila de debajo
	ld a,026h		;4859   ; y el ladrillo con el primer bocado
	call pinta		;485b
	call vdp_con_avisos		;485e   ; y con avisos
	ld a,(0e8a3h)		;4861   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	or 004h		;4864   ; el sonido de cavar
	ld (0e8a3h),a		;4866   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	jr fin_cava_dcha		;4869
cava_dcha_3:
	inc d			;486b   ; la columna de la derecha
	call vdp_sin_avisos		;486c
	ld a,027h		;486f   ; fogonazo
	call pinta		;4871
	inc e			;4874   ; la fila de debajo
	ld a,028h		;4875   ; y segundo bocado
	call pinta		;4877
	call vdp_con_avisos		;487a
	jr fin_cava_dcha		;487d
cava_dcha_5:
	inc d			;487f   ; la columna de la derecha
	call vdp_sin_avisos		;4880
	ld a,029h		;4883   ; fogonazo
	call pinta		;4885
	inc e			;4888   ; la fila de debajo
	ld a,02ah		;4889   ; y tercero
	call pinta		;488b
	call vdp_con_avisos		;488e
	jr fin_cava_dcha		;4891
cava_dcha_7:
	inc d			;4893   ; la columna de la derecha
	call vdp_sin_avisos		;4894
	xor a			;4897   ; sin fogonazo
	call pinta		;4898
	inc e			;489b   ; la fila de debajo
	ld a,02bh		;489c   ; y casi nada de ladrillo
	call pinta		;489e
	call vdp_con_avisos		;48a1
	jr fin_cava_dcha		;48a4
cava_dcha_9:
	inc d			;48a6   ; la columna de la derecha
	inc e			;48a7   ; y la fila de debajo
	call vdp_sin_avisos		;48a8
	ld a,(0f000h)		;48ab   ; vuelve lo que habia al lado
	call pinta		;48ae
	call vdp_con_avisos		;48b1
	xor a			;48b4
	ld (0e8aah),a		;48b5   ; por donde va la excavacion
	call casilla_del_mapa		;48b8
	ld a,0ffh		;48bb   ; hueco
	ld (hl),a			;48bd
	call apunta_hueco		;48be   ; a la lista de los que se cierran
	xor a			;48c1
	ld (0e8a0h),a		;48c2   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	jp deja_de_cavar_dcha		;48c5
cava_a_la_izquierda:
	ld a,(0e8aah)		;48c8   ; por donde va la excavacion
	and a			;48cb
	jr nz,sigue_cavando_izq		;48cc   ; ya habia empezado
	ld a,(0e803h)		;48ce   ; columna del jugador
	ld d,a			;48d1
	dec d			;48d2   ; al lado tiene que estar vacio
	ld a,(0e802h)		;48d3   ; fila del jugador
	ld e,a			;48d6
	call casilla_del_mapa		;48d7   ; la casilla de su izquierda
	ld a,(hl)			;48da   ; lo que hay en ella
	and a			;48db   ; nada
	jr z,cava_izq_suelo		;48dc
	cp 0ffh		;48de   ; hueco abierto
	jr nz,deja_de_cavar_izq		;48e0
cava_izq_suelo:
	inc e			;48e2
	call casilla_del_mapa		;48e3   ; la de debajo
	ld a,(hl)			;48e6   ; lo que hay en ella
	cp 002h		;48e7   ; y debajo del hueco, un ladrillo de verdad
	jr nz,deja_de_cavar_izq		;48e9
	inc d			;48eb
	dec e			;48ec
	ld a,d			;48ed
	ld (0e803h),a		;48ee   ; columna del jugador
	ld a,e			;48f1
	ld (0e802h),a		;48f2   ; fila del jugador
	call centra_columna_jugador		;48f5   ; se coloca justo en su casilla
sigue_cavando_izq:
	call guardia_a_la_izquierda		;48f8   ; hay un guardia encima?
	ld a,(0e943h)		;48fb   ; 1 si un guardia ha tapado la excavacion
	and a			;48fe
	jp nz,excavacion_tapada		;48ff   ; entonces se deja a medias
	call centra_fila_jugador		;4902
	ld a,(0e803h)		;4905   ; columna del jugador
	ld d,a			;4908
	ld a,(0e802h)		;4909   ; fila del jugador
	ld e,a			;490c
	ld hl,0e8aah		;490d   ; por donde va la excavacion
	inc (hl)			;4910   ; un paso mas
	ld a,048h		;4911   ; el jugador mirando a la izquierda con el soplete
	ld (0e806h),a		;4913   ; figura del jugador
	ld a,(hl)			;4916
	cp 001h		;4917   ; paso 1
	jr z,cava_izq_1		;4919
	cp 003h		;491b   ; pasos 3, 5 y 7
	jr z,cava_izq_3		;491d
	cp 005h		;491f
	jr z,cava_izq_5		;4921
	cp 007h		;4923
	jr z,cava_izq_7		;4925
	cp 009h		;4927   ; paso 9: hueco abierto
	jr z,cava_izq_9		;4929
	jr fin_cava_izq		;492b
deja_de_cavar_izq:
	ld a,(0e8a0h)		;492d   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	res 1,a		;4930   ; fuera el aviso
	ld (0e8a0h),a		;4932   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
fin_cava_izq:
	ret			;4935
cava_izq_1:
	dec d			;4936   ; la columna de la izquierda
	call casilla_del_mapa		;4937
	ld a,(hl)			;493a   ; lo que hay en ella
	ld (0f000h),a		;493b   ; lo que habia, para luego
	call vdp_sin_avisos		;493e   ; el VDP, sin avisos
	ld a,025h		;4941   ; fogonazo
	call pinta		;4943
	inc e			;4946   ; la fila de debajo
	ld a,026h		;4947   ; y primer bocado
	call pinta		;4949
	call vdp_con_avisos		;494c   ; y con avisos
	ld a,(0e8a3h)		;494f   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	or 004h		;4952   ; el sonido de cavar
	ld (0e8a3h),a		;4954   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	jr fin_cava_izq		;4957
cava_izq_3:
	dec d			;4959   ; la columna de la izquierda
	call vdp_sin_avisos		;495a
	ld a,027h		;495d   ; fogonazo
	call pinta		;495f
	inc e			;4962   ; la fila de debajo
	ld a,028h		;4963   ; y segundo bocado
	call pinta		;4965
	call vdp_con_avisos		;4968
	jr fin_cava_izq		;496b
cava_izq_5:
	dec d			;496d   ; la columna de la izquierda
	call vdp_sin_avisos		;496e
	ld a,029h		;4971   ; fogonazo
	call pinta		;4973
	inc e			;4976   ; la fila de debajo
	ld a,02ah		;4977   ; y tercero
	call pinta		;4979
	call vdp_con_avisos		;497c
	jr fin_cava_izq		;497f
cava_izq_7:
	dec d			;4981   ; la columna de la izquierda
	call vdp_sin_avisos		;4982
	xor a			;4985   ; sin fogonazo
	call pinta		;4986
	inc e			;4989   ; la fila de debajo
	ld a,02bh		;498a   ; y casi nada de ladrillo
	call pinta		;498c
	call vdp_con_avisos		;498f
	jr fin_cava_izq		;4992
cava_izq_9:
	dec d			;4994   ; la columna de la izquierda
	inc e			;4995   ; y la fila de debajo
	call vdp_sin_avisos		;4996
	ld a,(0f000h)		;4999   ; vuelve lo que habia al lado
	call pinta		;499c
	call vdp_con_avisos		;499f
	xor a			;49a2
	ld (0e8aah),a		;49a3   ; por donde va la excavacion
	call casilla_del_mapa		;49a6
	ld a,0ffh		;49a9   ; hueco
	ld (hl),a			;49ab
	call apunta_hueco		;49ac   ; a la lista de los que se cierran
	xor a			;49af
	ld (0e8a0h),a		;49b0   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	jp deja_de_cavar_izq		;49b3
guardia_a_la_izquierda:
	ld a,(0e802h)		;49b6   ; fila del jugador
	ld e,a			;49b9
	ld a,(0e803h)		;49ba   ; columna del jugador
	ld d,a			;49bd
	dec d			;49be   ; la casilla de la izquierda
	jr guardia_en_casilla		;49bf
guardia_a_la_derecha:
	ld a,(0e802h)		;49c1   ; fila del jugador
	ld e,a			;49c4
	ld a,(0e803h)		;49c5   ; columna del jugador
	ld d,a			;49c8
	inc d			;49c9   ; la de la derecha
guardia_en_casilla:
	ld a,(0e873h)		;49ca   ; el doble de los guardias que hay
	srl a		;49cd
	ld b,a			;49cf
	ld hl,0e81ah		;49d0   ; fila y columna de los guardias
guardia_en_fila:
	ld a,(hl)			;49d3
	cp e			;49d4
	jr z,guardia_en_columna		;49d5
	inc hl			;49d7
guardia_siguiente:
	inc hl			;49d8
	djnz guardia_en_fila		;49d9
	ld a,000h		;49db
	ld (0e943h),a		;49dd   ; 1 si un guardia ha tapado la excavacion
	ret			;49e0
guardia_en_columna:
	inc hl			;49e1
	ld a,(hl)			;49e2
	cp d			;49e3
	jr z,si_lo_hay		;49e4
	jr guardia_siguiente		;49e6
si_lo_hay:
	ld a,001h		;49e8
	ld (0e943h),a		;49ea   ; 1 si un guardia ha tapado la excavacion
	ret			;49ed
excavacion_tapada:
	call vdp_sin_avisos		;49ee
	ld a,002h		;49f1   ; el ladrillo queda como estaba
	inc e			;49f3
	call pinta		;49f4
	ld a,(0e8aah)		;49f7   ; por donde va la excavacion
	and a			;49fa
	jr z,olvida_excavacion		;49fb
	ld a,(0f000h)		;49fd   ; y al lado, lo que hubiera
	dec e			;4a00
	call pinta		;4a01
olvida_excavacion:
	call vdp_con_avisos		;4a04
	xor a			;4a07
	ld (0e8aah),a		;4a08   ; por donde va la excavacion
	ld (0e8a0h),a		;4a0b   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	ret			;4a0e
coge_oro:
	push bc			;4a0f
	push de			;4a10
	push hl			;4a11
	ld a,(0e803h)		;4a12   ; columna del jugador
	ld d,a			;4a15
	ld a,(0e802h)		;4a16   ; fila del jugador
	ld e,a			;4a19
	call casilla_del_mapa		;4a1a   ; la casilla donde esta
	xor a			;4a1d
	ld (hl),a			;4a1e   ; la casilla, vacia
	call pinta		;4a1f   ; a la pantalla
	ld hl,(0e941h)		;4a22   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	dec hl			;4a25   ; uno menos
	ld (0e941h),hl		;4a26   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	ld de,000fah		;4a29   ; 250 puntos
	call suma_puntos		;4a2c   ; al marcador
	ld a,(0e8a3h)		;4a2f   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	set 1,a		;4a32   ; el sonido del oro
	ld (0e8a3h),a		;4a34   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	pop hl			;4a37
	pop de			;4a38
	pop bc			;4a39
	ret			;4a3a
coloca_a_todos:		; De casillas a puntos, para el jugador y los guardias
	ld hl,0e803h		;4a3b   ; el jugador
	ld de,0e805h		;4a3e   ; lo que asoma a la derecha en su columna, de 0 a 7
	ld bc,0e801h		;4a41   ; sus puntos en pantalla
	call a_puntos		;4a44
	ld a,(0e873h)		;4a47   ; el doble de los guardias que hay
	ld b,a			;4a4a
	srl b		;4a4b
	ld hl,04a83h		;4a4d   ; la tabla con las direcciones de cada guardia
coloca_guardia:
	push bc			;4a50
	ld c,(hl)			;4a51
	inc hl			;4a52
	ld b,(hl)			;4a53
	inc hl			;4a54   ; donde van sus puntos
	ld e,(hl)			;4a55
	inc hl			;4a56
	ld d,(hl)			;4a57
	push hl			;4a58
	push de			;4a59
	ex de,hl			;4a5a
	inc de			;4a5b
	ld a,(de)			;4a5c
	ld l,a			;4a5d
	inc de			;4a5e
	ld a,(de)			;4a5f
	ld h,a			;4a60
	pop de			;4a61
	call a_puntos		;4a62   ; a su sitio
	pop hl			;4a65
	inc hl			;4a66
	inc hl			;4a67
	inc hl			;4a68
	pop bc			;4a69
	djnz coloca_guardia		;4a6a
	ld a,(0e873h)		;4a6c   ; el doble de los guardias que hay
	ld c,a			;4a6f
	ld a,00ah		;4a70
	sub c			;4a72   ; los que faltan hasta cinco...
	jr z,fin_coloca		;4a73   ; ya estan los cinco
	ld b,a			;4a75
	ld a,c			;4a76
	ld hl,0e81ah		;4a77   ; fila y columna de los guardias
	add a,l			;4a7a
	ld l,a			;4a7b
	ld a,012h		;4a7c   ; ...en una fila que no existe
guardia_que_no_hay:
	ld (hl),a			;4a7e
	inc hl			;4a7f
	djnz guardia_que_no_hay		;4a80
fin_coloca:
	ret			;4a82

; ----------------------------------------------------------------------
; DATOS donde_esta_cada_guardia: Tres direcciones por guardia: puntos, lo que
;   asoma y casilla
;   0x4a83..0x4aa1  (30 bytes)
DATA_donde_esta_cada_guardia:
	defb 011h,0e8h,025h,0e8h,01bh,0e8h,013h,0e8h,027h,0e8h,01dh,0e8h,015h,0e8h,029h,0e8h	; 4a83  ..%.....'.....).
	defb 01fh,0e8h,017h,0e8h,02bh,0e8h,021h,0e8h,019h,0e8h,02dh,0e8h,023h,0e8h	; 4a93  ....+.!...-.#.

; ======================================================================
; CODIGO 0x4aa1..0x4cc9  (552 bytes)
; ======================================================================


apunta_hueco:
	ld b,01bh		;4aa1   ; 27 huecos como mucho
	ld hl,0e600h		;4aa3   ; los huecos abiertos: tiempo, fila y columna, hasta 27
busca_sitio:
	ld a,(hl)			;4aa6
	and a			;4aa7   ; libre
	jr z,hueco_nuevo		;4aa8
	inc hl			;4aaa
	inc hl			;4aab
	inc hl			;4aac
	djnz busca_sitio		;4aad   ; tres bytes por hueco
	ret			;4aaf
hueco_nuevo:
	ld a,0b2h		;4ab0   ; se cerrara dentro de 178 vueltas
	ld (hl),a			;4ab2
	inc hl			;4ab3
	ld (hl),e			;4ab4
	inc hl			;4ab5
	ld (hl),d			;4ab6
	ret			;4ab7
cierra_huecos:
	ld b,01bh		;4ab8
	ld hl,0e600h		;4aba   ; los huecos abiertos: tiempo, fila y columna, hasta 27
mira_hueco:
	push bc			;4abd
	ld a,(hl)			;4abe
	and a			;4abf   ; este no se usa
	jr nz,hueco_abierto		;4ac0
hueco_libre:
	inc hl			;4ac2
	inc hl			;4ac3
	inc hl			;4ac4
siguiente_hueco:
	pop bc			;4ac5
	djnz mira_hueco		;4ac6
	ret			;4ac8
hueco_abierto:
	dec a			;4ac9   ; una vuelta menos
	ld (hl),a			;4aca
	and a			;4acb
	jr nz,hueco_casi_cerrado		;4acc   ; aun no
	inc hl			;4ace
	ld e,(hl)			;4acf
	inc hl			;4ad0
	ld d,(hl)			;4ad1
	push hl			;4ad2
	ld a,(0e81bh)		;4ad3   ; hay algun guardia dentro?
	cp d			;4ad6
	call z,tapa_guardia_1		;4ad7
	ld a,(0e81dh)		;4ada   ; fila y columna de los guardias
	cp d			;4add
	call z,tapa_guardia_2		;4ade
	ld a,(0e81fh)		;4ae1   ; fila y columna de los guardias
	cp d			;4ae4
	call z,tapa_guardia_3		;4ae5
	ld a,(0e821h)		;4ae8   ; fila y columna de los guardias
	cp d			;4aeb
	call z,tapa_guardia_4		;4aec
	ld a,(0e823h)		;4aef   ; fila y columna de los guardias
	cp d			;4af2
	call z,tapa_guardia_5		;4af3
	ld a,(0e803h)		;4af6   ; o el jugador?
	cp d			;4af9
	call z,tapa_jugador		;4afa
	call vdp_sin_avisos		;4afd   ; el VDP, sin avisos
	call casilla_del_mapa		;4b00
	ld a,(hl)			;4b03   ; lo que hay en ella
	cp 007h		;4b04   ; habia caido oro dentro
	jr nz,hueco_cerrado		;4b06
	push hl			;4b08
	ld hl,(0e941h)		;4b09   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	dec hl			;4b0c   ; se pierde, pero cuenta como cogido
	ld (0e941h),hl		;4b0d   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	pop hl			;4b10
hueco_cerrado:
	ld a,002h		;4b11   ; otra vez ladrillo
	ld (hl),a			;4b13
	call pinta		;4b14   ; a la pantalla
	call vdp_con_avisos		;4b17
	pop hl			;4b1a
	inc hl			;4b1b
	jr siguiente_hueco		;4b1c
hueco_casi_cerrado:
	cp 008h		;4b1e   ; a falta de 8 vueltas
	jr nz,hueco_cerrandose		;4b20
	inc hl			;4b22
	ld e,(hl)			;4b23
	inc hl			;4b24
	ld d,(hl)			;4b25
	push hl			;4b26
	call vdp_sin_avisos		;4b27
	ld a,00bh		;4b2a   ; el dibujo medio lleno
	call pinta		;4b2c
	call vdp_con_avisos		;4b2f
	pop hl			;4b32
	inc hl			;4b33
	jr siguiente_hueco		;4b34
hueco_cerrandose:
	cp 010h		;4b36   ; a falta de 16
	jp nz,hueco_libre		;4b38
	inc hl			;4b3b
	ld e,(hl)			;4b3c
	inc hl			;4b3d
	ld d,(hl)			;4b3e
	push hl			;4b3f
	call vdp_sin_avisos		;4b40
	ld a,00ah		;4b43   ; el dibujo con el fondo lleno
	call pinta		;4b45
	call vdp_con_avisos		;4b48
	pop hl			;4b4b
	inc hl			;4b4c
	jp siguiente_hueco		;4b4d
tapa_guardia_1:		; Si estaba en esa casilla, reaparece arriba
	ld a,(0e81ah)		;4b50   ; fila y columna de los guardias
	cp e			;4b53
	ret nz			;4b54
	push de			;4b55
	ld a,01eh		;4b56   ; 30 vueltas sin poder matar
	ld (0e720h),a		;4b58   ; lo que falta para que reaparezca cada guardia
	call columna_al_azar		;4b5b   ; una columna libre al azar
	ld hl,0e81bh		;4b5e   ; fila y columna de los guardias
	ld (hl),a			;4b61
	ld a,c			;4b62
	ld (0e81ah),a		;4b63   ; fila y columna de los guardias
	ld bc,0e811h		;4b66   ; a puntos de pantalla
	call a_puntos		;4b69
	ld a,050h		;4b6c   ; la figura de reaparecer
	ld (0e82eh),a		;4b6e   ; figura de cada guardia
	ld de,00001h		;4b71
	call pierde_su_oro		;4b74   ; si llevaba oro, se pierde
	pop de			;4b77
	ret			;4b78
tapa_guardia_2:
	ld a,(0e81ch)		;4b79   ; fila y columna de los guardias
	cp e			;4b7c
	ret nz			;4b7d
	push de			;4b7e
	ld a,01eh		;4b7f   ; 30 vueltas
	ld (0e721h),a		;4b81   ; lo que falta para que reaparezca cada guardia
	call columna_al_azar		;4b84   ; columna al azar
	ld hl,0e81dh		;4b87   ; fila y columna de los guardias
	ld (hl),a			;4b8a
	ld a,c			;4b8b
	ld (0e81ch),a		;4b8c   ; fila y columna de los guardias
	ld bc,0e813h		;4b8f   ; Y y X de los guardias, en puntos
	call a_puntos		;4b92
	ld a,050h		;4b95   ; la figura de reaparecer
	ld (0e82fh),a		;4b97   ; figura de cada guardia
	ld de,00002h		;4b9a
	call pierde_su_oro		;4b9d   ; su oro
	pop de			;4ba0
	ret			;4ba1
tapa_guardia_3:
	ld a,(0e81eh)		;4ba2   ; fila y columna de los guardias
	cp e			;4ba5
	ret nz			;4ba6
	push de			;4ba7
	ld a,01eh		;4ba8   ; 30 vueltas
	ld (0e722h),a		;4baa   ; lo que falta para que reaparezca cada guardia
	call columna_al_azar		;4bad   ; columna al azar
	ld hl,0e81fh		;4bb0   ; fila y columna de los guardias
	ld (hl),a			;4bb3
	ld a,c			;4bb4
	ld (0e81eh),a		;4bb5   ; fila y columna de los guardias
	ld bc,0e815h		;4bb8   ; Y y X de los guardias, en puntos
	call a_puntos		;4bbb
	ld a,050h		;4bbe   ; la figura de reaparecer
	ld (0e830h),a		;4bc0   ; figura de cada guardia
	ld de,00003h		;4bc3
	call pierde_su_oro		;4bc6   ; su oro
	pop de			;4bc9
	ret			;4bca
tapa_guardia_4:
	ld a,(0e820h)		;4bcb   ; fila y columna de los guardias
	cp e			;4bce
	ret nz			;4bcf
	push de			;4bd0
	ld a,01eh		;4bd1   ; 30 vueltas
	ld (0e723h),a		;4bd3   ; lo que falta para que reaparezca cada guardia
	call columna_al_azar		;4bd6   ; columna al azar
	ld hl,0e821h		;4bd9   ; fila y columna de los guardias
	ld (hl),a			;4bdc
	ld a,c			;4bdd
	ld (0e820h),a		;4bde   ; fila y columna de los guardias
	ld bc,0e817h		;4be1   ; Y y X de los guardias, en puntos
	call a_puntos		;4be4
	ld a,050h		;4be7   ; la figura de reaparecer
	ld (0e831h),a		;4be9   ; y la figura
	ld de,00004h		;4bec
	call pierde_su_oro		;4bef   ; su oro
	pop de			;4bf2
	ret			;4bf3
tapa_guardia_5:
	ld a,(0e822h)		;4bf4   ; fila y columna de los guardias
	cp e			;4bf7
	ret nz			;4bf8
	push de			;4bf9
	ld a,01eh		;4bfa   ; 30 vueltas
	ld (0e724h),a		;4bfc   ; lo que falta para que reaparezca cada guardia
	call columna_al_azar		;4bff   ; columna al azar
	ld hl,0e823h		;4c02   ; fila y columna de los guardias
	ld (hl),a			;4c05
	ld a,c			;4c06
	ld (0e822h),a		;4c07   ; fila y columna de los guardias
	ld bc,0e819h		;4c0a   ; Y y X de los guardias, en puntos
	call a_puntos		;4c0d
	ld a,050h		;4c10   ; la figura de reaparecer
	ld (0e832h),a		;4c12   ; figura de cada guardia
	ld de,00005h		;4c15
	call pierde_su_oro		;4c18   ; su oro
	pop de			;4c1b
	ret			;4c1c
tapa_jugador:
	ld a,(0e802h)		;4c1d   ; fila del jugador
	cp e			;4c20
	jr nz,fin_tapa_jugador		;4c21
	ld a,001h		;4c23   ; lo mirara el bucle en la misma vuelta
	ld (0e8a9h),a		;4c25   ; 1 si lo han pillado
fin_tapa_jugador:
	ret			;4c28
pierde_su_oro:
	ld hl,0e725h		;4c29   ; 1 si el guardia que toca lleva oro
	xor a			;4c2c
	ld (hl),a			;4c2d
	add hl,de			;4c2e
	ld a,(hl)			;4c2f   ; no llevaba
	and a			;4c30
	jr z,fin_pierde_oro		;4c31
	xor a			;4c33
	ld (hl),a			;4c34
	ld hl,(0e941h)		;4c35   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	dec hl			;4c38   ; cuenta como cogido: el nivel se puede acabar igual
	ld (0e941h),hl		;4c39   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
fin_pierde_oro:
	ret			;4c3c
pinta_portada:
	ld d,00bh		;4c3d
	ld e,00ah		;4c3f
	ld hl,04ceeh		;4c41   ; LICENSED FROM
	call escribe_texto		;4c44
	ld d,00ch		;4c47
	ld e,00ch		;4c49
	ld hl,04cfch		;4c4b   ; BRODERBUND SOFTWARE
	call escribe_texto		;4c4e
	ld d,00eh		;4c51
	ld e,00fh		;4c53
	ld hl,04d10h		;4c55   ; COPYRIGHT 1983
	call escribe_texto		;4c58
	ld d,00fh		;4c5b
	ld e,011h		;4c5d
	ld hl,04d1fh		;4c5f   ; BY DOUG SMITH
	call escribe_texto		;4c62
	ld d,002h		;4c65
	ld e,011h		;4c67
	ld hl,04d2dh		;4c69   ; y el dibujo del titulo, a trozos
	call escribe_texto		;4c6c
	ld d,002h		;4c6f
	ld e,00fh		;4c71
	ld hl,04d39h		;4c73
	call escribe_texto		;4c76
	ld d,003h		;4c79
	ld e,010h		;4c7b
	ld hl,04d44h		;4c7d
	call escribe_texto		;4c80
	ld d,004h		;4c83
	ld e,00eh		;4c85
	ld hl,04d47h		;4c87
	call escribe_texto		;4c8a
	ld d,002h		;4c8d
	ld e,006h		;4c8f
	ld hl,04d4dh		;4c91
	call escribe_texto		;4c94
	ld a,01fh		;4c97   ; dos caracteres sueltos
	ld d,008h		;4c99
	ld e,005h		;4c9b
	call pinta		;4c9d
	ld a,01fh		;4ca0
	ld e,d			;4ca2
	ld d,006h		;4ca3
	call pinta		;4ca5
	ld b,e			;4ca8
	ld d,e			;4ca9   ; una escalera
	ld e,006h		;4caa
	ld a,005h		;4cac
escalera_de_portada:
	push bc			;4cae
	call pinta		;4caf
	pop bc			;4cb2
	inc e			;4cb3
	djnz escalera_de_portada		;4cb4
	ld hl,04cc9h		;4cb6   ; las letras grandes
letra_grande:
	ld a,(hl)			;4cb9
	cp 0ffh		;4cba   ; 0xFF cierra la lista
	ret z			;4cbc
	inc hl			;4cbd
	ld e,(hl)			;4cbe
	inc hl			;4cbf
	ld d,(hl)			;4cc0
	inc hl			;4cc1
	push hl			;4cc2
	call letra_de_3_por_3		;4cc3   ; el primer caracter y donde va
	pop hl			;4cc6
	jr letra_grande		;4cc7

; ----------------------------------------------------------------------
; DATOS letras_grandes: Primer caracter, fila y columna de cada trozo de 3 por
;   3 del titulo; 0xFF cierra
;   0x4cc9..0x4cee  (37 bytes)
DATA_letras_grandes:
	defb 0a0h,001h,002h,0ach,001h,005h,0d0h,001h,008h,0d3h,001h,00bh,0a3h,005h,00ah,0a6h	; 4cc9  ................
	defb 005h,00dh,0a9h,005h,010h,0a9h,005h,013h,0d3h,005h,016h,0d6h,005h,019h,0dch,005h	; 4cd9  ................
	defb 01ch,0d9h,009h,019h,0ffh	; 4ce9

; ----------------------------------------------------------------------
; DATOS textos_de_portada: LICENSED FROM, BRODERBUND SOFTWARE, COPYRIGHT 1983,
;   BY DOUG SMITH y tiras de casillas del dibujo. 0xFF cierra cada uno
;   0x4cee..0x4d54  (102 bytes)
DATA_textos_de_portada:
	defb 04ch,049h,043h,045h,04eh,053h,045h,044h,000h,046h,052h,04fh,04dh,0ffh,042h,052h	; 4cee  LICENSED.FROM.BR
	defb 04fh,044h,045h,052h,042h,055h,04eh,044h,000h,053h,04fh,046h,054h,057h,041h,052h	; 4cfe  ODERBUND.SOFTWAR
	defb 045h,0ffh,043h,04fh,050h,059h,052h,049h,047h,048h,054h,000h,031h,039h,038h,033h	; 4d0e  E.COPYRIGHT.1983
	defb 0ffh,042h,059h,000h,044h,04fh,055h,047h,000h,053h,04dh,049h,054h,048h,0ffh,002h	; 4d1e  .BY.DOUG.SMITH..
	defb 002h,002h,003h,002h,003h,003h,003h,002h,002h,002h,0ffh,002h,005h,002h,002h,028h	; 4d2e  ...............(
	defb 002h,002h,002h,002h,002h,0ffh,005h,008h,0ffh,011h,000h,027h,020h,005h,0ffh,004h	; 4d3e  ...........' ...
	defb 004h,004h,004h,004h,004h,0ffh	; 4d4e

; ======================================================================
; CODIGO 0x4d54..0x4dbc  (104 bytes)
; ======================================================================


letra_de_3_por_3:
	ld c,003h		;4d54   ; tres filas
fila_de_letra:
	ld b,003h		;4d56   ; de tres
trozo_de_letra:
	push bc			;4d58
	call pinta		;4d59   ; el trozo
	inc a			;4d5c   ; el siguiente dibujo
	inc d			;4d5d   ; a su derecha
	pop bc			;4d5e
	djnz trozo_de_letra		;4d5f
	ld h,00dh		;4d61   ; en el juego de caracteres, la fila de abajo esta 16 mas alla
	add a,h			;4d63
	inc e			;4d64   ; la fila de debajo
	dec d			;4d65   ; tres columnas atras
	dec d			;4d66
	dec d			;4d67
	dec c			;4d68
	jr nz,fila_de_letra		;4d69
	ret			;4d6b
pinta_parte_de_abajo:		; La raya del suelo y los letreros SCORE, MEN y LEVEL
	push hl			;4d6c
	xor a			;4d6d
	ld e,010h		;4d6e
	ld d,a			;4d70
	call pinta		;4d71
	inc d			;4d74
	call pinta		;4d75
	inc d			;4d78
	ld a,00ch		;4d79   ; 28 trozos de raya
	ld b,01ch		;4d7b
trozo_de_raya:
	push bc			;4d7d
	call pinta		;4d7e
	pop bc			;4d81
	inc d			;4d82
	djnz trozo_de_raya		;4d83
	xor a			;4d85
	call pinta		;4d86
	inc d			;4d89
	call pinta		;4d8a
	ld d,000h		;4d8d
	ld e,011h		;4d8f
	ld hl,04dbch		;4d91   ; SCORE
	call escribe_texto		;4d94
	ld d,00eh		;4d97
	ld e,011h		;4d99
	ld hl,04dc4h		;4d9b   ; MEN
	call escribe_texto		;4d9e
	ld d,015h		;4da1
	ld e,011h		;4da3
	ld hl,04dc9h		;4da5   ; LEVEL
	call escribe_texto		;4da8
	ld d,000h		;4dab
	ld e,012h		;4dad
	ld b,020h		;4daf   ; y la ultima fila en blanco
blanco_de_abajo:
	xor a			;4db1   ; nada
	push bc			;4db2
	call pinta		;4db3
	pop bc			;4db6
	inc d			;4db7   ; las 32 columnas
	djnz blanco_de_abajo		;4db8
	pop hl			;4dba
	ret			;4dbb

; ----------------------------------------------------------------------
; DATOS textos_de_abajo: SCORE, MEN y LEVEL
;   0x4dbc..0x4dd5  (25 bytes)
DATA_textos_de_abajo:
	defb 000h,000h,053h,043h,04fh,052h,045h,0ffh,000h,04dh,045h,04eh,0ffh,000h,04ch,045h	; 4dbc  ..SCORE..MEN..LE
	defb 056h,045h,04ch,000h,000h,000h,000h,000h,0ffh	; 4dcc  VEL......

; ======================================================================
; CODIGO 0x4dd5..0x57a0  (2507 bytes)
; ======================================================================


escribe_texto:		; Desde HL, en columna D y fila E, hasta un 0xFF
	push af			;4dd5   ; la columna y la fila se devuelven como estaban
	push de			;4dd6
escribe_letra:
	ld a,(hl)			;4dd7   ; una letra
	cp 0ffh		;4dd8
	jr z,fin_texto		;4dda
	push hl			;4ddc
	call pinta		;4ddd   ; a la pantalla
	pop hl			;4de0
	inc d			;4de1   ; la columna siguiente
	inc hl			;4de2
	jr escribe_letra		;4de3
fin_texto:
	pop de			;4de5
	pop af			;4de6
	ret			;4de7
colores_de_guardias:
	ld a,(0e873h)		;4de8   ; el doble de los guardias que hay
	srl a		;4deb
	ld b,a			;4ded
	ld a,005h		;4dee
	and a			;4df0
	sbc a,b			;4df1
	ld c,a			;4df2
	ld hl,0e85bh		;4df3   ; sprites de los guardias: colores
	ld a,008h		;4df6   ; rojo para los que hay
guardia_rojo:
	ld (hl),a			;4df8
	inc hl			;4df9
	djnz guardia_rojo		;4dfa
	ld a,c			;4dfc
	and a			;4dfd
	jr z,fin_colores		;4dfe
	ld b,c			;4e00
	xor a			;4e01   ; y sin color los demas
guardia_sin_color:
	ld (hl),a			;4e02
	inc hl			;4e03
	djnz guardia_sin_color		;4e04
fin_colores:
	ret			;4e06
lee_mandos:
	call vdp_sin_avisos		;4e07
	ld a,00fh		;4e0a   ; elige el puerto 1
	ld e,08fh		;4e0c
	call 00093h		;4e0e   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;4e11   ; y lo lee
	call 00096h		;4e13   ; BIOS RDPSG - Reads value from PSG-register
	and 03fh		;4e16   ; seis bits: apretado es un cero
	bit 5,a		;4e18   ; boton 2: cavar a la derecha
	jr nz,boton_1		;4e1a
	ld a,(0e8a0h)		;4e1c   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	and a			;4e1f
	jr nz,mira_teclado		;4e20   ; si no estaba cavando ya
	ld a,001h		;4e22
	ld (0e8a0h),a		;4e24   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	jr mira_teclado		;4e27
boton_1:
	bit 4,a		;4e29   ; boton 1: cavar a la izquierda
	jr nz,mira_teclado		;4e2b
	ld a,(0e8a0h)		;4e2d   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	and a			;4e30
	jr nz,mira_teclado		;4e31
	ld a,002h		;4e33
	ld (0e8a0h),a		;4e35   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
mira_teclado:
	ld (0e8a1h),a		;4e38   ; el mando: arriba, abajo, izquierda, derecha y dos botones
	cp 03fh		;4e3b   ; si se usa el mando, el teclado no cuenta
	jr nz,sin_teclado		;4e3d
	ld a,008h		;4e3f   ; los cursores y el espacio
	call 00141h		;4e41   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 0f1h		;4e44   ; el resto de teclas de la fila, fuera
	ld b,a			;4e46
	push bc			;4e47
	ld a,005h		;4e48   ; la fila de la X y la Z
	call 00141h		;4e4a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	pop bc			;4e4d
	and 0a0h		;4e4e   ; solo esas dos
	rrc a		;4e50   ; cuatro sitios a la derecha, a los huecos que han quedado
	rrc a		;4e52
	rrc a		;4e54
	rrc a		;4e56
	or b			;4e58
	ld (0e910h),a		;4e59   ; los cursores, con un cero en el que se aprieta
	bit 1,a		;4e5c   ; la X: cavar a la derecha
	jr nz,tecla_z		;4e5e
	ld a,(0e8a0h)		;4e60   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	and a			;4e63
	jr nz,tecla_espacio		;4e64
	ld a,001h		;4e66
	ld (0e8a0h),a		;4e68   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	jr tecla_espacio		;4e6b
tecla_z:
	bit 3,a		;4e6d   ; la Z: cavar a la izquierda
	jr nz,tecla_espacio		;4e6f
	ld a,(0e8a0h)		;4e71   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	and a			;4e74
	jr nz,tecla_espacio		;4e75
	ld a,002h		;4e77
	ld (0e8a0h),a		;4e79   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
tecla_espacio:
	ld a,(0e910h)		;4e7c   ; los cursores, con un cero en el que se aprieta
	bit 0,a		;4e7f   ; el espacio: quieto
	jr nz,fin_mandos		;4e81
sin_teclado:
	ld a,0ffh		;4e83
	ld (0e910h),a		;4e85   ; los cursores, con un cero en el que se aprieta
fin_mandos:
	call vdp_con_avisos		;4e88
	ret			;4e8b
salen_las_escaleras:
	call vdp_sin_avisos		;4e8c   ; el VDP, sin avisos
	ld de,00000h		;4e8f   ; hay alguna escondida?
	ld hl,(0e871h)		;4e92   ; bytes de la lista de escaleras escondidas
	and a			;4e95
	sbc hl,de		;4e96
	jr z,escaleras_fuera		;4e98
	srl h		;4e9a   ; dos bytes por escalera
	rr l		;4e9c
	ex de,hl			;4e9e
	ld hl,0e000h		;4e9f   ; la lista
saca_escalera:
	push de			;4ea2   ; cuantas faltan
	ld e,(hl)			;4ea3
	inc hl			;4ea4
	ld d,(hl)			;4ea5
	inc hl			;4ea6
	push hl			;4ea7
	call casilla_del_mapa		;4ea8   ; su casilla
	ld a,005h		;4eab   ; escalera de verdad
	ld (hl),a			;4ead
	push bc			;4eae
	call pinta		;4eaf   ; y a la pantalla
	pop bc			;4eb2
	pop hl			;4eb3
	pop de			;4eb4
	dec de			;4eb5   ; una menos
	ld a,e			;4eb6
	and a			;4eb7
	jr nz,saca_escalera		;4eb8   ; hasta que DE sea cero
	ld a,d			;4eba
	and a			;4ebb
	jr nz,saca_escalera		;4ebc
escaleras_fuera:
	ld hl,0ffffh		;4ebe   ; la marca de que ya han salido
	ld (0e941h),hl		;4ec1   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	call vdp_con_avisos		;4ec4   ; y con avisos
	ret			;4ec7
prepara_mapa:
	call trae_nivel		;4ec8   ; trae el nivel a 0xE400
	ld hl,00000h		;4ecb
	ld (0e941h),hl		;4ece   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	ld (0e871h),hl		;4ed1   ; bytes de la lista de escaleras escondidas
	ld hl,0e400h		;4ed4   ; el mapa en juego: 32 por 16 casillas, un byte cada una
	ld c,000h		;4ed7
prepara_fila:
	ld b,000h		;4ed9
prepara_casilla:
	ld a,(hl)			;4edb
	call apunta_casilla		;4edc   ; la mira
	inc hl			;4edf
	inc b			;4ee0
	ld a,020h		;4ee1   ; 32 columnas
	cp b			;4ee3
	jp nz,prepara_casilla		;4ee4
	inc c			;4ee7
	ld a,010h		;4ee8   ; 16 filas
	cp c			;4eea
	jp nz,prepara_fila		;4eeb
	ret			;4eee
apunta_casilla:
	push bc			;4eef
	push de			;4ef0
	push hl			;4ef1
	push af			;4ef2
	cp 006h		;4ef3   ; escalera escondida
	jr nz,mira_si_es_oro		;4ef5
	ld de,0e000h		;4ef7   ; las escaleras escondidas del nivel: fila y columna
	ld hl,(0e871h)		;4efa   ; bytes de la lista de escaleras escondidas
	push hl			;4efd
	add hl,de			;4efe
	ld (hl),c			;4eff   ; su fila...
	inc hl			;4f00
	ld (hl),b			;4f01   ; ...y su columna, a la lista
	pop hl			;4f02
	inc hl			;4f03
	inc hl			;4f04
	ld (0e871h),hl		;4f05   ; bytes de la lista de escaleras escondidas
	pop af			;4f08
	xor a			;4f09   ; y en su sitio, nada
	push af			;4f0a
mira_si_es_oro:
	pop af			;4f0b
	cp 007h		;4f0c   ; oro
	jr nz,fin_apunta		;4f0e
	ld hl,(0e941h)		;4f10   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	inc hl			;4f13   ; uno mas
	ld (0e941h),hl		;4f14   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
fin_apunta:
	pop hl			;4f17
	pop de			;4f18
	pop bc			;4f19
	ret			;4f1a
pinta_nivel:
	call borra_si_no_vale		;4f1b
	ld d,009h		;4f1e   ; hay jugador?
	call cuenta_piezas		;4f20
	ld a,000h		;4f23
	cp e			;4f25
	jp z,nivel_sin_acabar		;4f26   ; sin jugador no se puede jugar
	ld d,008h		;4f29   ; y guardias?
	call cuenta_piezas		;4f2b
	ld a,000h		;4f2e
	cp e			;4f30
	jp z,nivel_sin_acabar		;4f31   ; sin guardias, tampoco
	ld a,0d0h		;4f34   ; sin sprites
	ld hl,03b00h		;4f36
	call escribe_vram		;4f39
	ld hl,00000h		;4f3c
	ld (0e873h),hl		;4f3f   ; el doble de los guardias que hay
	ld e,l			;4f42
	ld c,010h		;4f43   ; 16 filas
pinta_fila:
	ld d,000h		;4f45
	ld b,020h		;4f47   ; 32 columnas
pinta_casilla:
	push bc			;4f49
	call casilla_del_mapa		;4f4a
	ld a,(hl)			;4f4d   ; lo que hay en ella
	cp 009h		;4f4e   ; el jugador
	call z,aqui_el_jugador		;4f50
	cp 008h		;4f53   ; un guardia
	call z,aqui_un_guardia		;4f55
	cp 006h		;4f58   ; una escalera escondida
	call z,aqui_escondida		;4f5a
	cp 001h		;4f5d   ; un ladrillo falso
	call z,aqui_falso		;4f5f
	call pinta		;4f62   ; a la pantalla
	inc d			;4f65
	pop bc			;4f66
	djnz pinta_casilla		;4f67
	inc e			;4f69
	dec c			;4f6a
	jr nz,pinta_fila		;4f6b
	ld b,00ah		;4f6d   ; lo que asoman, a cero
	xor a			;4f6f
	ld hl,0e824h		;4f70   ; lo que asoman los guardias en su casilla
sin_asomar:
	ld (hl),a			;4f73
	inc hl			;4f74
	djnz sin_asomar		;4f75   ; los diez bytes
	call colores_de_guardias		;4f77   ; sus colores
	call figuras_de_salida		;4f7a   ; las figuras de salida
	call coloca_a_todos		;4f7d   ; y su sitio en la pantalla
	ret			;4f80
aqui_el_jugador:
	ld a,d			;4f81
	ld (0e803h),a		;4f82   ; columna del jugador
	ld a,e			;4f85
	ld (0e802h),a		;4f86   ; fila del jugador
	call casilla_del_mapa		;4f89
	xor a			;4f8c
	ld (hl),a			;4f8d   ; su casilla queda vacia
	ld (0e805h),a		;4f8e   ; lo que asoma a la derecha en su columna, de 0 a 7
	ld (0e804h),a		;4f91   ; lo que asoma el jugador hacia abajo en su fila, de 0 a 9
	ret			;4f94
aqui_un_guardia:
	push bc			;4f95
	push hl			;4f96
	call casilla_del_mapa		;4f97
	xor a			;4f9a
	ld (hl),a			;4f9b   ; su casilla queda vacia
	ld hl,(0e873h)		;4f9c   ; el doble de los guardias que hay
	ld bc,0e81bh		;4f9f   ; dos bytes por guardia
	push hl			;4fa2
	add hl,bc			;4fa3
	ld (hl),d			;4fa4
	ld bc,0e81ah		;4fa5   ; fila y columna de los guardias
	pop hl			;4fa8
	push hl			;4fa9
	add hl,bc			;4faa
	ld (hl),e			;4fab
	pop hl			;4fac
	inc hl			;4fad
	inc hl			;4fae
	ld (0e873h),hl		;4faf   ; el doble de los guardias que hay
	xor a			;4fb2
	pop hl			;4fb3
	pop bc			;4fb4
	ret			;4fb5
aqui_escondida:
	ld a,000h		;4fb6
	ld (hl),a			;4fb8   ; no se ve ni se pisa
	ret			;4fb9
aqui_falso:
	ld a,002h		;4fba   ; se dibuja igual que uno de verdad
	ret			;4fbc
a_puntos:		; De casilla a puntos de pantalla: X por 8 y Y por 10
	push bc			;4fbd
	ld a,(hl)			;4fbe
	sla a		;4fbf   ; por ocho
	sla a		;4fc1
	sla a		;4fc3
	add a,003h		;4fc5   ; el centro de la columna
	pop bc			;4fc7
	push hl			;4fc8
	ld h,b			;4fc9
	ld l,c			;4fca   ; la X, a su sitio
	ld (hl),a			;4fcb
	pop hl			;4fcc
	dec hl			;4fcd   ; un byte antes en los tres: la fila
	dec de			;4fce
	dec bc			;4fcf
	push bc			;4fd0
	ld a,(hl)			;4fd1
	sla a		;4fd2   ; por diez
	ld b,a			;4fd4
	sla a		;4fd5
	sla a		;4fd7
	add a,b			;4fd9
	add a,005h		;4fda   ; el centro de la fila
	pop hl			;4fdc
	ld (hl),a			;4fdd   ; la Y, a su sitio
	ret			;4fde
sube_figuras:		; B figuras de diez bytes, cada 32
	push af			;4fdf
	push bc			;4fe0
	push de			;4fe1
	push hl			;4fe2
sube_figura:
	call 00053h		;4fe3   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;4fe6
	ld c,a			;4fe9
	push bc			;4fea
	ld b,00ah		;4feb   ; diez lineas de alto
sube_linea:
	ld a,(de)			;4fed   ; una linea
	out (c),a		;4fee
	inc de			;4ff0
	djnz sube_linea		;4ff1   ; las diez
	ld bc,00020h		;4ff3   ; la siguiente
	add hl,bc			;4ff6
	pop bc			;4ff7
	djnz sube_figura		;4ff8
	pop hl			;4ffa   ; y todo como estaba
	pop de			;4ffb
	pop bc			;4ffc
	pop af			;4ffd
	ret			;4ffe
casilla_del_mapa:		; HL = casilla de la fila E y columna D
	push af			;4fff
	push de			;5000
	call por_32		;5001
	ld de,0e400h		;5004   ; el mapa en juego
	add hl,de			;5007
	pop de			;5008
	pop af			;5009
	ret			;500a
por_32:		; HL = E * 32 + D
	push de			;500b
	ld l,e			;500c
	ld h,000h		;500d
	add hl,hl			;500f   ; la fila, por dos
	add hl,hl			;5010   ; por cuatro
	add hl,hl			;5011   ; por ocho
	add hl,hl			;5012   ; por dieciseis
	add hl,hl			;5013   ; por 32
	ld e,d			;5014
	ld d,000h		;5015
	add hl,de			;5017   ; y la columna
	pop de			;5018
	ret			;5019
escribe_vram:		; Escribe A sin tocar nada mas
	push af			;501a
	push bc			;501b
	push de			;501c
	push hl			;501d
	call 0004dh		;501e   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;5021
	pop de			;5022
	pop bc			;5023
	pop af			;5024
	ret			;5025
vdp_sin_avisos:
	di			;5026
	ld bc,0c201h		;5027   ; registro 1 con 0xC2: el VDP deja de interrumpir
	jp 00047h		;502a   ; BIOS WRTVDP - Writes data in the VDP-register
vdp_con_avisos:
	ei			;502d
	ld bc,0e201h		;502e   ; y con 0xE2, vuelve
	jp 00047h		;5031   ; BIOS WRTVDP - Writes data in the VDP-register
direccion_de_dibujo:		; Cada casilla mide diez lineas: E * 10 lineas y D columnas
	push af			;5034
	push de			;5035
	push de			;5036
	ld b,000h		;5037   ; la fila por 10, repartida en caracter y linea
	srl e		;5039
	rr b		;503b
	srl e		;503d
	rr b		;503f
	srl b		;5041
	srl b		;5043
	srl b		;5045
	srl b		;5047
	srl b		;5049
	ld a,e			;504b
	pop de			;504c
	add a,e			;504d
	ld h,a			;504e
	sla d		;504f   ; la columna por 8
	sla d		;5051
	sla d		;5053
	ld l,d			;5055
	ld d,000h		;5056
	ld e,b			;5058   ; la linea dentro del caracter
	add hl,de			;5059
	pop de			;505a
	pop af			;505b
	ret			;505c
dibujo_del_caracter:		; HL = BC + A * 10
	push bc			;505d
	push de			;505e
	ld h,000h		;505f
	ld l,a			;5061
	add hl,hl			;5062   ; el doble
	ld d,h			;5063
	ld e,l			;5064
	add hl,hl			;5065   ; por cuatro
	add hl,hl			;5066   ; y por ocho
	add hl,de			;5067   ; ocho mas dos: diez
	add hl,bc			;5068   ; desde donde empiezan los dibujos
	pop de			;5069
	pop bc			;506a
	ret			;506b
pinta_dibujo:
	push af			;506c
	push bc			;506d
	push de			;506e
	push hl			;506f
	push bc			;5070   ; donde empiezan los dibujos
	ld b,h			;5071
	ld c,l			;5072
	call dibujo_del_caracter		;5073   ; de que dibujo se trata
	pop bc			;5076
	push hl			;5077
	push bc			;5078
	call direccion_de_dibujo		;5079   ; y donde va
	pop de			;507c
	add hl,de			;507d
	pop de			;507e
	ld a,008h		;507f   ; lineas que caben en este caracter
	and a			;5081
	sbc a,b			;5082
	ld c,a			;5083
	ld b,a			;5084   ; las mismas lineas
	push bc			;5085
	call 00053h		;5086   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;5089
	ld a,(00007h)		;508a
	ld c,a			;508d
pinta_arriba:
	ld a,(hl)			;508e
	out (c),a		;508f
	inc hl			;5091
	inc de			;5092
	djnz pinta_arriba		;5093
	pop bc			;5095
	ld a,00ah		;5096   ; y las que quedan
	and a			;5098
	sbc a,c			;5099
	ld b,a			;509a   ; las que faltan hasta diez
	ex de,hl			;509b
	push de			;509c
	ld de,00008h		;509d
	and a			;50a0
	sbc hl,de		;50a1   ; vuelve ocho lineas atras
	pop de			;50a3
	inc h			;50a4   ; en el caracter de debajo
	call 00053h		;50a5   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;50a8
	ld a,(00007h)		;50a9
	ld c,a			;50ac
pinta_abajo:
	ld a,(hl)			;50ad   ; una linea
	out (c),a		;50ae   ; al VDP
	inc hl			;50b0
	djnz pinta_abajo		;50b1
	pop hl			;50b3   ; y todo como estaba
	pop de			;50b4
	pop bc			;50b5
	pop af			;50b6
	ret			;50b7
pinta:		; A en la columna D y la fila E: dibujo y color
	ld bc,00000h		;50b8   ; los dibujos
	ld hl,076a2h		;50bb
	call pinta_dibujo		;50be
	ld bc,02000h		;50c1   ; los colores
	ld hl,080a2h		;50c4   ; su tabla
	jp pinta_dibujo		;50c7
multiplica:		; HL = HL por DE: nadie la llama
	push af			;50ca
	push bc			;50cb
	ld c,l			;50cc
	ld b,h			;50cd
	ld hl,00000h		;50ce
	ld a,00fh		;50d1   ; quince bits
multiplica_bit:
	sla e		;50d3
	rl d		;50d5
	jr nc,multiplica_sigue		;50d7
	add hl,bc			;50d9
multiplica_sigue:
	add hl,hl			;50da   ; el resultado, al doble
	dec a			;50db
	jr nz,multiplica_bit		;50dc
	or d			;50de   ; los quince
	jp p,fin_multiplica		;50df
	add hl,bc			;50e2
fin_multiplica:
	pop bc			;50e3
	pop af			;50e4
	ret			;50e5
suma_puntos:		; DE puntos mas
	push af			;50e6
	push bc			;50e7
	push de			;50e8
	push hl			;50e9
	ld hl,(0e862h)		;50ea   ; las cuatro cifras bajas de los puntos
	add hl,de			;50ed
	ld b,h			;50ee
	ld c,l			;50ef
	ld de,02710h		;50f0   ; 10000
	and a			;50f3
	sbc hl,de		;50f4
	jr c,guarda_bajas		;50f6
	ld (0e862h),hl		;50f8   ; las cuatro cifras bajas de los puntos
	ld hl,(0e864h)		;50fb   ; las tres cifras altas de los puntos
	inc hl			;50fe   ; las cifras altas, una mas
	ld de,003e8h		;50ff   ; mil: ya no cabe
	and a			;5102
	push hl			;5103
	sbc hl,de		;5104
	pop hl			;5106
	jr c,guarda_altas		;5107
	ld hl,0270fh		;5109   ; 9.999.999 y no pasa
	ld (0e862h),hl		;510c   ; las cuatro cifras bajas de los puntos
	ld hl,003e7h		;510f
guarda_altas:
	ld (0e864h),hl		;5112   ; las tres cifras altas de los puntos
	jr puntos_a_letras		;5115
guarda_bajas:
	ld (0e862h),bc		;5117   ; las cuatro cifras bajas de los puntos
puntos_a_letras:
	ld hl,(0e862h)		;511b   ; las cuatro cifras bajas de los puntos
	ld de,0e886h		;511e   ; los puntos en letras: cifras bajas
	call numero_a_letras		;5121   ; a letras
	ld hl,(0e864h)		;5124   ; las tres cifras altas de los puntos
	ld de,0e880h		;5127   ; los puntos en letras: cifras altas
	call numero_a_letras		;512a   ; y las altas
	pop hl			;512d
	pop de			;512e
	pop bc			;512f
	pop af			;5130
	ret			;5131
pinta_hombres_y_nivel:
	push af			;5132
	push bc			;5133
	push de			;5134
	push hl			;5135
	ld hl,(0e868h)		;5136   ; hombres que quedan
	ld de,0e892h		;5139   ; los hombres en letras
	call numero_a_letras		;513c   ; a letras
	ld hl,(0e866h)		;513f   ; nivel
	ld de,0e88ch		;5142   ; el nivel en letras
	call numero_a_letras		;5145   ; a letras
	ld d,012h		;5148   ; columna 18
	ld e,011h		;514a
	ld hl,0e895h		;514c   ; los hombres en letras
	call pinta_tres		;514f
	ld d,01bh		;5152   ; columna 27
	ld e,011h		;5154
	ld hl,0e88fh		;5156   ; el nivel en letras
	call pinta_tres		;5159   ; tres cifras
	pop hl			;515c
	pop de			;515d
	pop bc			;515e
	pop af			;515f
	ret			;5160
centra_columna_jugador:
	push hl			;5161
	push de			;5162
	ld hl,0e803h		;5163   ; columna del jugador
	ld de,0e801h		;5166   ; X del jugador, en puntos
	call columna_a_puntos		;5169
	pop de			;516c
	pop hl			;516d
	ret			;516e
centra_fila_jugador:
	push hl			;516f
	push de			;5170
	ld hl,0e802h		;5171   ; fila del jugador
	ld de,0e800h		;5174   ; Y del jugador, en puntos
	call fila_a_puntos		;5177
	pop de			;517a
	pop hl			;517b
	ret			;517c
centra_columna_guardia:
	push hl			;517d
	push de			;517e
	ld hl,0e701h		;517f   ; columna del guardia que toca
	ld de,0e738h		;5182   ; X del guardia que toca, en puntos
	call columna_a_puntos		;5185
	pop de			;5188
	pop hl			;5189
	ret			;518a
centra_fila_guardia:
	push hl			;518b
	push de			;518c
	ld hl,0e700h		;518d   ; fila del guardia que toca
	ld de,0e737h		;5190   ; Y del guardia que toca, en puntos
	call fila_a_puntos		;5193
	pop de			;5196
	pop hl			;5197
	ret			;5198
columna_a_puntos:
	push af			;5199
	ld a,(hl)			;519a
	sla a		;519b   ; por ocho
	sla a		;519d
	sla a		;519f
	add a,003h		;51a1   ; el centro
	ld (de),a			;51a3
	pop af			;51a4
	ret			;51a5
fila_a_puntos:
	push af			;51a6
	push bc			;51a7
	ld a,(hl)			;51a8
	sla a		;51a9   ; por diez: el doble...
	ld b,a			;51ab
	sla a		;51ac
	sla a		;51ae
	add a,b			;51b0   ; ...mas ocho veces
	add a,005h		;51b1   ; el centro
	ld (de),a			;51b3
	pop bc			;51b4
	pop af			;51b5
	ret			;51b6
casilla_del_jugador:
	ld hl,0e803h		;51b7   ; columna del jugador
	ld de,0e801h		;51ba   ; X del jugador, en puntos
	ld bc,0e805h		;51bd   ; lo que asoma a la derecha en su columna, de 0 a 7
	call entre_8		;51c0   ; X entre 8
	ld hl,0e802h		;51c3   ; fila del jugador
	ld de,0e800h		;51c6   ; Y del jugador, en puntos
	ld bc,0e804h		;51c9   ; lo que asoma el jugador hacia abajo en su fila, de 0 a 9
	call entre_10		;51cc   ; Y entre 10
	ret			;51cf
casillas_de_guardias:
	ld a,(0e873h)		;51d0   ; el doble de los guardias que hay
	srl a		;51d3
	ld b,a			;51d5
	ld hl,04a83h		;51d6   ; la tabla con sus direcciones
casilla_de_guardia:
	push bc			;51d9   ; la cuenta de guardias
	ld e,(hl)			;51da   ; la direccion de su X
	inc hl			;51db
	ld d,(hl)			;51dc
	inc hl			;51dd
	ld c,(hl)			;51de   ; la de lo que asoma
	inc hl			;51df
	ld b,(hl)			;51e0
	inc hl			;51e1
	push hl			;51e2
	push de			;51e3
	ex de,hl			;51e4   ; y la de su casilla
	ld a,(de)			;51e5
	ld l,a			;51e6
	inc de			;51e7
	ld a,(de)			;51e8
	ld h,a			;51e9
	pop de			;51ea
	call entre_8		;51eb   ; la columna
	dec de			;51ee   ; un byte antes en cada sitio: la Y
	dec hl			;51ef
	dec bc			;51f0
	call entre_10		;51f1   ; la fila
	pop hl			;51f4   ; la entrada siguiente
	inc hl			;51f5
	inc hl			;51f6
	pop bc			;51f7
	djnz casilla_de_guardia		;51f8
	ret			;51fa
entre_8:		; Columna a (HL) y lo que asoma a (BC)
	push bc			;51fb
	ld a,(de)			;51fc
	srl a		;51fd   ; entre ocho
	rr c		;51ff
	srl a		;5201   ; otra vez
	rr c		;5203
	srl a		;5205   ; y otra
	rr c		;5207
	srl c		;5209   ; los tres bits que salieron, a su sitio
	srl c		;520b
	srl c		;520d
	srl c		;520f
	srl c		;5211
	ld (hl),a			;5213   ; la columna
	ld a,c			;5214
	pop bc			;5215
	ld (bc),a			;5216   ; y lo que asoma
	ret			;5217
entre_10:		; Fila a (HL) y lo que asoma a (BC)
	push bc			;5218
	ld a,(de)			;5219
	ld c,000h		;521a
	ld b,00ah		;521c
resta_10:
	sub b			;521e
	inc c			;521f
	jr nc,resta_10		;5220
	add a,00ah		;5222   ; la ultima sobraba
	dec c			;5224
	ld (hl),c			;5225
	pop bc			;5226
	ld (bc),a			;5227
	ret			;5228
figuras_de_salida:
	ld a,008h		;5229   ; andar a la derecha: desde la figura 2
	ld (0e808h),a		;522b   ; figura de andar a la derecha que toca
	ld b,005h		;522e
	ld hl,0e838h		;5230   ; figura de andar a la derecha de cada guardia
salida_derecha:
	ld (hl),a			;5233
	inc hl			;5234
	djnz salida_derecha		;5235
	ld a,014h		;5237   ; a la izquierda: desde la 5
	ld (0e809h),a		;5239   ; figura de andar a la izquierda que toca
	ld b,005h		;523c
	ld hl,0e83dh		;523e   ; figura de andar a la izquierda de cada guardia
salida_izquierda:
	ld (hl),a			;5241
	inc hl			;5242
	djnz salida_izquierda		;5243
	ld a,020h		;5245   ; cuerda a la derecha: desde la 8
	ld (0e80ah),a		;5247   ; figura de la cuerda a la derecha que toca
	ld b,005h		;524a
	ld hl,0e842h		;524c   ; figura de la cuerda a la derecha de cada guardia
salida_cuerda_dcha:
	ld (hl),a			;524f
	inc hl			;5250
	djnz salida_cuerda_dcha		;5251
	ld a,02ch		;5253   ; cuerda a la izquierda: desde la 11
	ld (0e80bh),a		;5255   ; figura de la cuerda a la izquierda que toca
	ld b,005h		;5258
	ld hl,0e847h		;525a   ; figura de la cuerda a la izquierda de cada guardia
salida_cuerda_izq:
	ld (hl),a			;525d
	inc hl			;525e
	djnz salida_cuerda_izq		;525f
	ld a,038h		;5261   ; trepar: desde la 14
	ld (0e807h),a		;5263   ; figura de trepar que toca
	ld b,005h		;5266
	ld hl,0e833h		;5268   ; figura de trepar de cada guardia
salida_trepar:
	ld (hl),a			;526b
	inc hl			;526c
	djnz salida_trepar		;526d
	ld a,008h		;526f   ; el jugador, mirando a la derecha
	ld (0e806h),a		;5271   ; figura del jugador
	ld a,014h		;5274   ; los guardias, a la izquierda
	ld (0e82eh),a		;5276   ; figura de cada guardia
	ld (0e82fh),a		;5279   ; figura de cada guardia
	ld (0e830h),a		;527c   ; figura de cada guardia
	ld (0e831h),a		;527f   ; figura de cada guardia
	ld (0e832h),a		;5282   ; figura de cada guardia
	xor a			;5285
	ld (0e91bh),a		;5286   ; 1 si hay un guardia justo debajo
	ld (0e8a6h),a		;5289   ; pasos que faltan para volver a agarrarse a una cuerda
	ld (0e8a7h),a		;528c   ; 1 si esta cayendo
	ld (0e725h),a		;528f   ; 1 si el guardia que toca lleva oro
	ld (0e726h),a		;5292   ; 1 si lleva oro, para cada guardia
	ld (0e727h),a		;5295   ; 1 si lleva oro, para cada guardia
	ld (0e728h),a		;5298   ; 1 si lleva oro, para cada guardia
	ld (0e729h),a		;529b   ; 1 si lleva oro, para cada guardia
	ld (0e72ah),a		;529e   ; 1 si lleva oro, para cada guardia
	ld (0e720h),a		;52a1   ; lo que falta para que reaparezca cada guardia
	ld (0e721h),a		;52a4   ; lo que falta para que reaparezca cada guardia
	ld (0e722h),a		;52a7   ; lo que falta para que reaparezca cada guardia
	ld (0e723h),a		;52aa   ; lo que falta para que reaparezca cada guardia
	ld (0e724h),a		;52ad   ; lo que falta para que reaparezca cada guardia
	ld b,005h		;52b0
	ld hl,0e711h		;52b2   ; lo que esta haciendo cada guardia
sin_hacer_nada:
	ld (hl),a			;52b5
	inc hl			;52b6
	djnz sin_hacer_nada		;52b7
	ld (0e8aah),a		;52b9   ; por donde va la excavacion
	ld (0e8a0h),a		;52bc   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	call esconde_sprites		;52bf
	ld a,0b0h		;52c2   ; los guardias que no hay, fuera de la vista
	ld (0e812h),a		;52c4   ; Y y X de los guardias, en puntos
	ld (0e814h),a		;52c7   ; Y y X de los guardias, en puntos
	ld (0e816h),a		;52ca   ; Y y X de los guardias, en puntos
	ld (0e818h),a		;52cd   ; Y y X de los guardias, en puntos
	ret			;52d0
esconde_sprites:
	ld hl,03b00h		;52d1
	ld a,0d0h		;52d4   ; 0xD0: el VDP no pinta de ahi en adelante
	ld b,01eh		;52d6
esconde_uno:
	call escribe_vram		;52d8
	djnz esconde_uno		;52db
	ld a,0d0h		;52dd
	ld (0e84ch),a		;52df   ; sprites de los guardias listos para la pantalla: Y y X
	ld (0e84eh),a		;52e2   ; sprites de los guardias listos para la pantalla: Y y X
	ld (0e850h),a		;52e5   ; sprites de los guardias listos para la pantalla: Y y X
	ld (0e852h),a		;52e8   ; sprites de los guardias listos para la pantalla: Y y X
	ld (0e854h),a		;52eb   ; sprites de los guardias listos para la pantalla: Y y X
	ld (0e80ch),a		;52ee   ; sprite del jugador, listo para la pantalla: Y
	ret			;52f1
borra_mapa_en_pantalla:
	xor a			;52f2
	ld hl,03800h		;52f3
	ld bc,00280h		;52f6   ; las 20 filas de arriba
	call 00056h		;52f9   ; BIOS FILVRM - Fills VRAM with value
	ret			;52fc
borra_dibujos:
	xor a			;52fd
	ld hl,00000h		;52fe
	ld bc,01800h		;5301
	call 00056h		;5304   ; BIOS FILVRM - Fills VRAM with value
	ret			;5307
prepara_nivel:
	call figuras_de_salida		;5308
	call prepara_mapa		;530b
	call pinta_nivel		;530e
	call pinta_hombres_y_nivel		;5311
	call coloca_a_todos		;5314
	ld a,001h		;5317   ; los sprites, listos
	ld (0e8a4h),a		;5319   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	ret			;531c
abre_en_espiral:		; La pantalla aparece desde el centro
	call vdp_sin_avisos		;531d
	call quita_sprites		;5320
	ld hl,0394fh		;5323   ; el centro
	ld b,001h		;5326   ; vueltas cada vez mas largas
	ld a,l			;5328   ; cada casilla recupera su propio numero
	call 0004dh		;5329   ; BIOS WRTVRM - Writes data in VRAM
abre_vuelta:
	push bc			;532c
abre_derecha:
	inc hl			;532d   ; una columna mas
	call casilla_aparece		;532e   ; la ensena
	call pausa_espiral		;5331   ; la pausa
	djnz abre_derecha		;5334
	pop bc			;5336
	push bc			;5337
abre_abajo:
	ld de,00020h		;5338   ; una fila mas
	add hl,de			;533b
	call casilla_aparece		;533c   ; la ensena
	call pausa_espiral		;533f   ; la pausa
	djnz abre_abajo		;5342
	pop bc			;5344
	inc b			;5345
	push bc			;5346
abre_izquierda:
	dec hl			;5347   ; una columna menos
	call casilla_aparece		;5348   ; la ensena
	call pausa_espiral		;534b   ; la pausa
	djnz abre_izquierda		;534e
	pop bc			;5350
	push bc			;5351
abre_arriba:
	ld de,00020h		;5352   ; una fila menos
	and a			;5355
	sbc hl,de		;5356
	call casilla_aparece		;5358   ; la ensena
	call pausa_espiral		;535b   ; la pausa
	djnz abre_arriba		;535e
	pop bc			;5360
	inc b			;5361
	ld a,01eh		;5362   ; hasta 30
	cp b			;5364
	jr nc,abre_vuelta		;5365
	call vdp_con_avisos		;5367
	ret			;536a
cierra_en_espiral:		; Y se va desde fuera
	call vdp_sin_avisos		;536b
	call quita_sprites		;536e
	ld de,00020h		;5371
	ld hl,03740h		;5374   ; empieza fuera de la pantalla
	ld b,01eh		;5377   ; vueltas cada vez mas cortas
cierra_vuelta:
	push bc			;5379
cierra_abajo:
	ld de,00020h		;537a   ; una fila mas
	add hl,de			;537d
	call casilla_desaparece		;537e   ; la borra
	call pausa_espiral		;5381   ; la pausa
	djnz cierra_abajo		;5384
	pop bc			;5386
	push bc			;5387
cierra_derecha:
	inc hl			;5388   ; una columna mas
	call casilla_desaparece		;5389   ; la borra
	call pausa_espiral		;538c   ; la pausa
	djnz cierra_derecha		;538f
	pop bc			;5391
	dec b			;5392
	push bc			;5393
cierra_arriba:
	ld de,00020h		;5394   ; una fila menos
	and a			;5397
	sbc hl,de		;5398
	call casilla_desaparece		;539a   ; la borra
	call pausa_espiral		;539d   ; la pausa
	djnz cierra_arriba		;53a0
	pop bc			;53a2
	push bc			;53a3
cierra_izquierda:
	dec hl			;53a4   ; una columna menos
	xor a			;53a5
	call casilla_desaparece		;53a6   ; la borra
	call pausa_espiral		;53a9   ; la pausa de siempre
	djnz cierra_izquierda		;53ac
	pop bc			;53ae
	dec b			;53af   ; la vuelta siguiente, mas corta
	jp nz,cierra_vuelta		;53b0
	ret			;53b3
casilla_aparece:
	push hl			;53b4
	ld de,03800h		;53b5
	and a			;53b8
	sbc hl,de		;53b9
	jr c,fin_aparece		;53bb   ; por encima de la pantalla no pinta
	pop hl			;53bd
	push hl			;53be
	ld de,03a80h		;53bf   ; ni en el marcador
	and a			;53c2
	sbc hl,de		;53c3
	jr nc,fin_aparece		;53c5
	pop hl			;53c7
	ld a,l			;53c8   ; su numero es su sitio
	call 0004dh		;53c9   ; BIOS WRTVRM - Writes data in VRAM
	push hl			;53cc
	call pausa_espiral		;53cd
fin_aparece:
	pop hl			;53d0
	ret			;53d1
casilla_desaparece:
	push hl			;53d2
	ld de,03800h		;53d3
	and a			;53d6
	sbc hl,de		;53d7
	jr c,fin_desaparece		;53d9   ; fuera por arriba
	pop hl			;53db
	push hl			;53dc
	ld de,03a80h		;53dd
	and a			;53e0
	sbc hl,de		;53e1
	jr nc,fin_desaparece		;53e3   ; o en el marcador
	pop hl			;53e5
	xor a			;53e6   ; el caracter 0
	call 0004dh		;53e7   ; BIOS WRTVRM - Writes data in VRAM
	push hl			;53ea
	call pausa_espiral		;53eb
fin_desaparece:
	pop hl			;53ee
	ret			;53ef
pausa_espiral:
	push bc			;53f0
	rl b		;53f1   ; cuanto mas corta la vuelta, mas pausa: va a la misma velocidad
	rl b		;53f3
pausa_1:
	inc b			;53f5
	push bc			;53f6
pausa_2:
	inc b			;53f7
	push bc			;53f8
pausa_3:
	inc b			;53f9   ; hasta que B da la vuelta
	jr nz,pausa_3		;53fa
	pop bc			;53fc   ; tres cuentas, una dentro de otra
	jr nz,pausa_2		;53fd
	pop bc			;53ff
	jr nz,pausa_1		;5400
	pop bc			;5402
	ret			;5403
columna_al_azar:
	call busca_columnas_libres		;5404   ; la lista de columnas libres
	ld a,r		;5407   ; el registro R hace de azar
resta_hasta_caber:
	cp d			;5409
	jr c,elegida		;540a
	sub d			;540c
	jr resta_hasta_caber		;540d
elegida:
	ld hl,0e900h		;540f   ; columnas libres para reaparecer
	add a,l			;5412
	ld l,a			;5413
	ld a,(hl)			;5414
	ld hl,0e91eh		;5415   ; fila en la que reaparece
	ld (hl),c			;5418
	ret			;5419
busca_columnas_libres:
	ld hl,0e900h		;541a   ; columnas libres para reaparecer
	ld (0e91ch),hl		;541d   ; donde apuntar la siguiente columna libre
	ld hl,0e422h		;5420   ; la fila 1, columna 2
	ld de,00000h		;5423
	ld c,001h		;5426
fila_de_arriba:
	ld b,002h		;5428
columna_libre:
	ld a,(hl)			;542a
	and a			;542b
	call z,parece_libre		;542c
	inc b			;542f   ; 28 columnas
	inc hl			;5430
	ld a,01eh		;5431
	cp b			;5433
	jr nz,columna_libre		;5434
	inc hl			;5436   ; los dos bordes de cada lado
	inc hl			;5437
	inc hl			;5438
	inc hl			;5439
	ld a,d			;543a
	and a			;543b   ; alguna en esta fila?
	ret nz			;543c
	inc c			;543d   ; si no, la fila de debajo
	jr fila_de_arriba		;543e
parece_libre:
	push hl			;5440
	jr escalera_escondida_ahi		;5441
apunta_columna:
	ld hl,(0e91ch)		;5443   ; donde apuntar la siguiente columna libre
	ld (hl),b			;5446
	inc hl			;5447
	ld (0e91ch),hl		;5448   ; donde apuntar la siguiente columna libre
	inc d			;544b
sigue_buscando:
	pop hl			;544c
	ret			;544d
escalera_escondida_ahi:
	ld a,(0e871h)		;544e   ; donde saldra una escalera no vale
	and a			;5451
	jr z,apunta_columna		;5452
	srl a		;5454
	ld e,a			;5456
	ld hl,0e000h		;5457   ; las escaleras escondidas del nivel: fila y columna
mira_lista:
	ld a,(hl)			;545a
	cp c			;545b
	jr z,mira_lista_columna		;545c
	inc hl			;545e
siguiente_de_la_lista:
	inc hl			;545f
	dec e			;5460
	jr nz,mira_lista		;5461
	jr apunta_columna		;5463
mira_lista_columna:
	inc hl			;5465
	ld a,(hl)			;5466
	cp b			;5467
	jr z,sigue_buscando		;5468
	jr siguiente_de_la_lista		;546a
pantalla_de_record:
	call de_fabrica		;546c
	ld b,042h		;546f
	cp b			;5471
	ret nz			;5472   ; en los niveles propios no hay record
	call vdp_sin_avisos		;5473
	call quita_sprites		;5476
	call borra_mitad_de_arriba		;5479   ; pantalla en negro
	call pinta_letrero_record		;547c   ; LODE RUNNER y HI-SCORE
	ld a,001h		;547f
	ld (0e9f4h),a		;5481   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call nada_1		;5484
	call compara_record		;5487   ; hay record nuevo?
	call nada_2		;548a
	call escribe_record		;548d   ; los dos numeros
	call vdp_con_avisos		;5490
	ret			;5493
nada_1:		; Un `ret` suelto: aqui iba algo que quitaron
	ret			;5494
nada_2:		; Otro
	ret			;5495
pinta_letrero_record:
	ld hl,075f3h		;5496   ; LODE RUNNER
	ld a,00dh		;5499   ; hasta la columna 20
	ld d,007h		;549b
	add a,d			;549d
	ld (0e86eh),a		;549e   ; columna donde acaba el texto
	ld e,002h		;54a1
	push hl			;54a3
	call pinta_hasta		;54a4   ; a la pantalla
	pop hl			;54a7
	ld de,0000dh		;54a8
	add hl,de			;54ab   ; la raya de debajo
	ld a,00fh		;54ac
	ld d,007h		;54ae
	add a,d			;54b0
	ld (0e86eh),a		;54b1   ; columna donde acaba el texto
	ld e,003h		;54b4
	push hl			;54b6
	call pinta_hasta		;54b7   ; a la pantalla
	pop hl			;54ba
	ld de,0000fh		;54bb   ; y HI-SCORE
	add hl,de			;54be
	ld a,010h		;54bf
	ld d,007h		;54c1
	add a,d			;54c3
	ld (0e86eh),a		;54c4   ; columna donde acaba el texto
	ld e,004h		;54c7
	push hl			;54c9
	call pinta_hasta		;54ca   ; a la pantalla
	pop hl			;54cd
	ld a,03eh		;54ce   ; un punto suelto
	ld d,009h		;54d0
	ld e,006h		;54d2
	call pinta		;54d4
	ret			;54d7
compara_record:
	ld hl,(0e94ah)		;54d8   ; record: las tres altas
	ex de,hl			;54db
	ld hl,(0e864h)		;54dc   ; las tres cifras altas de los puntos
	and a			;54df
	sbc hl,de		;54e0   ; las cifras altas
	ret c			;54e2
	jr nz,record_nuevo		;54e3   ; mas altas: record
	ld hl,(0e948h)		;54e5   ; record: las cuatro cifras bajas
	ex de,hl			;54e8
	ld hl,(0e862h)		;54e9   ; las cuatro cifras bajas de los puntos
	and a			;54ec
	sbc hl,de		;54ed   ; las bajas
	ret c			;54ef
	jr record_nuevo		;54f0
record_nuevo:
	ld hl,(0e862h)		;54f2   ; las cuatro cifras bajas de los puntos
	ld (0e948h),hl		;54f5   ; record: las cuatro cifras bajas
	ld hl,(0e864h)		;54f8   ; las tres cifras altas de los puntos
	ld (0e94ah),hl		;54fb   ; record: las tres altas
	ret			;54fe
escribe_record:
	ld hl,(0e94ah)		;54ff   ; record: las tres altas
	ld de,0e880h		;5502   ; los puntos en letras: cifras altas
	call numero_a_letras		;5505   ; a letras
	ld hl,(0e948h)		;5508   ; record: las cuatro cifras bajas
	ld de,0e886h		;550b   ; los puntos en letras: cifras bajas
	call numero_a_letras		;550e   ; a letras
	ld hl,0e883h		;5511   ; el record, sin sus ceros de delante
	ld d,00bh		;5514
	ld e,006h		;5516
	call escribe_siete_cifras		;5518
	ld hl,(0e864h)		;551b   ; y los puntos vuelven a su sitio
	ld de,0e880h		;551e   ; los puntos en letras: cifras altas
	call numero_a_letras		;5521
	ld hl,(0e862h)		;5524   ; las cuatro cifras bajas de los puntos
	ld de,0e886h		;5527   ; los puntos en letras: cifras bajas
	call numero_a_letras		;552a
	ret			;552d
borra_mitad_de_arriba:
	ld e,000h		;552e
borra_fila:
	ld d,000h		;5530
borra_casilla:
	xor a			;5532   ; nada
	call pinta		;5533
	inc d			;5536   ; la columna siguiente
	ld a,020h		;5537
	cp d			;5539
	jr nc,borra_casilla		;553a
	inc e			;553c   ; la fila siguiente
	ld a,00fh		;553d   ; 16 filas
	cp e			;553f
	jr nc,borra_fila		;5540
	ret			;5542
quita_sprites:
	ld hl,03b00h		;5543
	ld a,0d0h		;5546
	call 0004dh		;5548   ; BIOS WRTVRM - Writes data in VRAM
	ret			;554b
escribe_siete_cifras:
	ld a,(hl)			;554c
	push hl			;554d
	call pinta		;554e
	pop hl			;5551
	inc hl			;5552
	inc d			;5553
	ld a,00eh		;5554   ; tres cifras altas
	cp d			;5556
	jr nz,escribe_siete_cifras		;5557
	inc hl			;5559   ; salta los huecos que hay entre las dos partes
	inc hl			;555a
cuatro_bajas:
	ld a,(hl)			;555b   ; una cifra
	push hl			;555c
	call pinta		;555d
	pop hl			;5560
	inc hl			;5561   ; la siguiente
	inc d			;5562
	ld a,012h		;5563   ; hasta la columna 18
	cp d			;5565
	jr nz,cuatro_bajas		;5566
	ret			;5568
gira_letrero:		; Lo llama la interrupcion
	call quita_sprites		;5569
	ld a,(0e875h)		;556c   ; cuenta de seis cuadros del letrero
	and a			;556f
	ret nz			;5570   ; un dibujo cada seis cuadros
paso_del_letrero:
	ld hl,(0e8e4h)		;5571   ; el paso siguiente del letrero
	jp (hl)			;5574   ; cada paso es una rutina de once bytes
letrero_1:
	push hl			;5575
	ld hl,0762ah		;5576
	call pinta_letrero		;5579   ; lo pinta
	pop hl			;557c
	jp letrero_sigue		;557d
letrero_2:
	push hl			;5580
	ld hl,0763eh		;5581
	call pinta_letrero		;5584   ; lo pinta
	pop hl			;5587
	jp letrero_sigue		;5588
letrero_3:
	push hl			;558b
	ld hl,07652h		;558c
	call pinta_letrero		;558f   ; lo pinta
	pop hl			;5592
	jp letrero_sigue		;5593
letrero_4:
	push hl			;5596
	ld hl,07666h		;5597
	call pinta_letrero		;559a   ; lo pinta
	pop hl			;559d
	jp letrero_sigue		;559e
letrero_5:
	push hl			;55a1
	ld hl,07652h		;55a2
	call pinta_letrero		;55a5   ; lo pinta
	pop hl			;55a8
	jp letrero_sigue		;55a9
letrero_6:
	push hl			;55ac
	ld hl,0767ah		;55ad
	call pinta_letrero		;55b0   ; lo pinta
	pop hl			;55b3
	jp letrero_sigue		;55b4
letrero_7:
	push hl			;55b7
	ld hl,0768eh		;55b8
	call pinta_letrero		;55bb   ; lo pinta
	pop hl			;55be
	jp letrero_sigue		;55bf
letrero_8:
	push hl			;55c2
	ld hl,0767ah		;55c3
	call pinta_letrero		;55c6   ; lo pinta
	pop hl			;55c9
	jp letrero_sigue		;55ca
letrero_9:
	push hl			;55cd
	ld hl,07652h		;55ce
	call pinta_letrero		;55d1   ; lo pinta
	pop hl			;55d4
	jp letrero_sigue		;55d5
letrero_10:
	push hl			;55d8
	ld hl,07666h		;55d9
	call pinta_letrero		;55dc   ; lo pinta
	pop hl			;55df
	jp letrero_sigue		;55e0
letrero_11:
	push hl			;55e3
	ld hl,07652h		;55e4
	call pinta_letrero		;55e7   ; lo pinta
	pop hl			;55ea
	jp letrero_sigue		;55eb
letrero_12:
	push hl			;55ee
	ld hl,0763eh		;55ef
	call pinta_letrero		;55f2   ; lo pinta
	pop hl			;55f5
	jp letrero_sigue		;55f6
letrero_sigue:
	push hl			;55f9
	call toca_algo		;55fa
	ld hl,03fffh		;55fd   ; se ha tocado algo?
	sbc hl,de		;5600
	jr z,letrero_siguiente		;5602
	ld a,001h		;5604   ; entonces es la ultima vuelta
	ld (0e8e6h),a		;5606   ; vueltas que le quedan al letrero
	ld hl,0008ch		;5609   ; tambien toca el paso siguiente, pero la direccion buena se escribe encima en 0x5614
	ld (0e8e4h),hl		;560c   ; el paso siguiente del letrero
letrero_siguiente:
	pop hl			;560f
	ld de,0000bh		;5610   ; once bytes mas alla
	add hl,de			;5613
	ld (0e8e4h),hl		;5614   ; el paso siguiente del letrero
	ld hl,paso_del_letrero		;5617   ; doce pasos
	ld de,00084h		;561a
	add hl,de			;561d
	ex de,hl			;561e
	ld hl,(0e8e4h)		;561f   ; el paso siguiente del letrero
	and a			;5622
	sbc hl,de		;5623
	ret c			;5625
	ld hl,letrero_1		;5626   ; vuelta entera: al primero
	ld (0e8e4h),hl		;5629   ; el paso siguiente del letrero
	ld a,(0e8e6h)		;562c   ; vueltas que le quedan al letrero
	dec a			;562f
	ld (0e8e6h),a		;5630   ; vueltas que le quedan al letrero
	ret nz			;5633   ; quedan vueltas
	ld (0e8a8h),a		;5634   ; 1 mientras gira el letrero final
	res 0,a		;5637   ; bit de un registro que nadie guarda: no hace nada
	ld a,(0e8a8h)		;5639   ; 1 mientras gira el letrero final
	ld a,009h		;563c
	ld (0e8e6h),a		;563e   ; vueltas que le quedan al letrero
	ret			;5641
pinta_letrero:
	ld a,00ah		;5642   ; diez caracteres
	ld d,00bh		;5644   ; desde la columna 11
	add a,d			;5646
	ld (0e86eh),a		;5647   ; columna donde acaba el texto
	ld e,007h		;564a   ; fila 7
	push hl			;564c
	call pinta_hasta		;564d
	pop hl			;5650
	ld de,0000ah		;5651
	add hl,de			;5654
	ld a,00ah		;5655
	ld d,00bh		;5657
	add a,d			;5659
	ld (0e86eh),a		;565a   ; columna donde acaba el texto
	ld e,008h		;565d   ; y fila 8
	push hl			;565f
	call pinta_hasta		;5660
	pop hl			;5663
	ret			;5664
toca_algo:		; D = mando, E = teclado; 0x3F y 0xFF si nada
	ld a,00fh		;5665   ; el puerto 1
	ld e,08fh		;5667
	call 00093h		;5669   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;566c
	call 00096h		;566e   ; BIOS RDPSG - Reads value from PSG-register
	and 03fh		;5671
	ld d,a			;5673
	ld b,009h		;5674   ; las diez filas del teclado
toca_fila:
	ld a,b			;5676
	call 00141h		;5677   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;567a
	jr nz,toca_algo_fin		;567c
	dec b			;567e
	jp p,toca_fila		;567f
toca_algo_fin:
	ld e,a			;5682
	ret			;5683
pantalla_y_espera:		; Pinta la portada y espera cuatro segundos
	push hl			;5684   ; adonde ir despues
	ld bc,08201h		;5685
	call 00047h		;5688   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,0d0h		;568b   ; la primera Y de los sprites
	ld hl,03b00h		;568d
	call escribe_vram		;5690
	call borra_dibujos		;5693
	ld a,084h		;5696   ; sin sprites ni marcador
	ld (0e8a4h),a		;5698   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	call pinta_portada		;569b   ; el dibujo
	call casillas_en_orden		;569e   ; cada casilla con su dibujo
	call vdp_con_avisos		;56a1
	ei			;56a4
	xor a			;56a5
	ld (0e860h),a		;56a6   ; cuenta de cuadros
espera_portada:
	call toca_algo		;56a9
	ld a,03fh		;56ac
	cp d			;56ae   ; nada en el mando
	jr nz,a_empezar		;56af
	ld a,0ffh		;56b1
	cp e			;56b3   ; ni en el teclado
	jr nz,a_empezar		;56b4
	halt			;56b6
	ld a,(0e860h)		;56b7   ; cuenta de cuadros
	cp 0e6h		;56ba   ; 230 cuadros
	jr c,espera_portada		;56bc
	pop hl			;56be
	jp (hl)			;56bf   ; a lo que dijera quien llamo
a_empezar:
	pop hl			;56c0
	jp empieza_partida		;56c1
juega_sola:
	call de_fabrica		;56c4
	cp 042h		;56c7   ; solo con niveles de fabrica
	jp nz,a_la_portada		;56c9
	di			;56cc
	ld bc,08201h		;56cd   ; pantalla apagada
	call 00047h		;56d0   ; BIOS WRTVDP - Writes data in the VDP-register
	call borra_mapa_en_pantalla		;56d3
	call pinta_parte_de_abajo		;56d6
	call pinta_hombres_y_nivel		;56d9
	ld hl,0e600h		;56dc   ; sin huecos
	ld b,07fh		;56df
	xor a			;56e1
juega_sola_huecos:
	ld (hl),a			;56e2
	inc hl			;56e3
	djnz juega_sola_huecos		;56e4
	xor a			;56e6
	ld (0e91ah),a		;56e7   ; por donde va la demostracion
	ld de,00000h		;56ea
	call suma_puntos		;56ed
	call pinta_puntos		;56f0
	ld a,003h		;56f3   ; un poco mas rapido de lo normal
	ld (0e861h),a		;56f5   ; cuadros por paso: cuanto menos, mas rapido
	call prepara_nivel		;56f8   ; el mapa y los sprites
	call 00044h		;56fb   ; BIOS ENASCR - Displays the screen
	call vdp_sin_avisos		;56fe
	call abre_en_espiral		;5701   ; se abre en espiral
	call copia_sprites		;5704   ; los sprites, por primera vez
	call vdp_con_avisos		;5707
	ei			;570a
	ld hl,demostracion_mueve		;570b   ; las vueltas de su propio bucle
	ld (0e94ch),hl		;570e   ; adonde volver despues de moverse
	ld hl,demostracion_lo_demas		;5711
	ld (0e94eh),hl		;5714   ; adonde volver despues de caer
bucle_demostracion:
	ld b,008h		;5717
	call toca_algo		;5719
	ld a,03fh		;571c
	cp d			;571e
	jp nz,empieza_partida		;571f   ; si se toca algo, a jugar
	ld a,0ffh		;5722
	cp e			;5724
	jp nz,empieza_partida		;5725
	call casilla_del_jugador		;5728
	jp cae_o_no		;572b   ; cae o se mueve
demostracion_mueve:
	call mueve_o_cava		;572e
	call lee_guion		;5731   ; y la tecla que toca, del guion
demostracion_lo_demas:
	call casillas_de_guardias		;5734   ; donde estan los guardias
	call mueve_guardias		;5737   ; y que hacen
	call cierra_huecos		;573a   ; los huecos
	ld a,(0e941h)		;573d   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	and a			;5740
	call z,salen_las_escaleras		;5741   ; sin oro: las escaleras
	cp 0ffh		;5744   ; ya salidas y arriba del todo: ganada
	jr nz,demostracion_pinta		;5746
	ld a,(0e802h)		;5748   ; fila del jugador
	and a			;574b
	jr nz,demostracion_pinta		;574c
	ld a,(0e804h)		;574e   ; lo que asoma el jugador hacia abajo en su fila, de 0 a 9
	cp 006h		;5751
	jp c,demostracion_ganada		;5753
demostracion_pinta:
	ld a,(0e8a4h)		;5756   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	set 0,a		;5759
	ld (0e8a4h),a		;575b   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
demostracion_espera:
	ld a,(0e8a4h)		;575e   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	bit 0,a		;5761
	jr nz,demostracion_espera		;5763
	jp bucle_demostracion		;5765
lee_guion:
	ld hl,(0e93fh)		;5768   ; el guion de la demostracion
	ld a,(0e91ah)		;576b   ; por donde va la demostracion
	ld e,a			;576e
	ld d,000h		;576f
	add hl,de			;5771
	ld d,(hl)			;5772   ; la tecla
	inc hl			;5773
	ld b,(hl)			;5774   ; la fila en la que cambia
	ld a,001h		;5775   ; 1 y 2 son cavar
	cp d			;5777
	jr z,guion_cava		;5778
	ld a,002h		;577a
	cp d			;577c
	jr nz,guion_mira_sitio		;577d
guion_cava:
	ld (0e8a0h),a		;577f   ; que hay que cavar: bit 0 a la derecha, bit 1 a la izquierda
	jr guion_siguiente		;5782
guion_mira_sitio:
	ld a,(0e802h)		;5784   ; fila del jugador
	cp b			;5787   ; ha llegado a esa fila?
	jr nz,guion_pulsa		;5788
	inc hl			;578a
	ld c,(hl)			;578b
	ld a,(0e803h)		;578c   ; columna del jugador
	cp c			;578f   ; y a esa columna?
	jr nz,guion_pulsa		;5790
guion_siguiente:
	ld a,(0e91ah)		;5792   ; por donde va la demostracion
	ld b,003h		;5795   ; tres bytes por orden
	add a,b			;5797
	ld (0e91ah),a		;5798   ; por donde va la demostracion
guion_pulsa:
	ld a,d			;579b
	ld (0e8a1h),a		;579c   ; y pasa por ser el mando
	ret			;579f

; ----------------------------------------------------------------------
; DATOS guion: Ordenes de la demostracion: tecla, fila y columna en la que
;   cambia. Un 1 o un 2 en vez de tecla es cavar
;   0x57a0..0x585d  (189 bytes)
DATA_guion:
	defb 07bh,00eh,006h,076h,00bh,012h,07bh,00bh,00dh,07dh,00eh,00dh,077h,00eh,01dh,07ah	; 57a0  {..v..{..}..w..z
	defb 00ch,019h,076h,006h,01dh,079h,00bh,013h,075h,00eh,01dh,07bh,00eh,010h,076h,00ch	; 57b0  ..v..y..u..{..v.
	defb 01dh,07bh,00ch,015h,07ah,002h,006h,076h,000h,010h,077h,003h,017h,07bh,006h,013h	; 57c0  .{..z..v..w..{..
	defb 075h,00eh,01dh,07bh,00eh,010h,076h,00ch,01dh,07bh,00ch,015h,07ah,005h,00ch,07bh	; 57d0  u..{..v..{..z..{
	defb 005h,009h,001h,001h,000h,07bh,005h,005h,002h,002h,000h,077h,005h,006h,002h,002h	; 57e0  .....{.....w....
	defb 000h,077h,005h,007h,002h,002h,000h,077h,005h,008h,002h,002h,000h,07bh,006h,005h	; 57f0  .w.....w.....{..
	defb 002h,002h,000h,077h,006h,006h,002h,002h,000h,077h,006h,007h,002h,002h,000h,07bh	; 5800  ...w.....w.....{
	defb 007h,005h,002h,002h,000h,077h,007h,006h,002h,002h,000h,07bh,008h,005h,077h,008h	; 5810  .....w.....{..w.
	defb 005h,002h,002h,000h,07bh,00bh,004h,077h,00bh,008h,001h,001h,000h,077h,00eh,01dh	; 5820  ....{..w.....w..
	defb 07ah,00ch,019h,076h,000h,01bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5830  z..v............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5840  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5850  .............

; ======================================================================
; CODIGO 0x585d..0x58b0  (83 bytes)
; ======================================================================


creditos:		; Los cinco autores, con los niveles que hizo cada uno
	ld bc,08201h		;585d   ; pantalla apagada mientras se escribe
	call 00047h		;5860   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,0d0h		;5863
	ld hl,03b00h		;5865
	call escribe_vram		;5868
	call borra_dibujos		;586b
	ld d,004h		;586e   ; de cuatro en cuatro filas
	ld e,002h		;5870
	ld hl,058b0h		;5872   ; M. NIITANI
	call escribe_texto		;5875
	ld e,005h		;5878
	ld hl,058c5h		;587a   ; W. ISHIMARU
	call escribe_texto		;587d
	ld e,008h		;5880
	ld hl,058d7h		;5882   ; S. MIYAKE
	call escribe_texto		;5885
	ld e,00bh		;5888
	ld hl,058e9h		;588a   ; K. OOTANI
	call escribe_texto		;588d
	ld e,00eh		;5890
	ld hl,058feh		;5892   ; R. TAKIMOTO
	call escribe_texto		;5895
	call vdp_sin_avisos		;5898
	ld hl,02100h		;589b   ; unos segundos, o hasta que se toque algo
espera_creditos:
	call toca_algo		;589e   ; nada en el mando?
	ld a,03fh		;58a1   ; ni en el teclado?
	cp d			;58a3
	ret nz			;58a4
	ld a,0ffh		;58a5
	cp e			;58a7
	ret nz			;58a8
	dec l			;58a9   ; la cuenta de dos bytes
	jr nz,espera_creditos		;58aa
	dec h			;58ac
	jr nz,espera_creditos		;58ad
	ret			;58af   ; se acabo el tiempo

; ----------------------------------------------------------------------
; DATOS autores: Cinco apellidos y los niveles que hizo cada uno. El 07 es el
;   dibujo del oro
;   0x58b0..0x591a  (106 bytes)
DATA_autores:
	defb 04dh,000h,04eh,049h,049h,054h,041h,04eh,049h,000h,000h,007h,007h,007h,000h,032h	; 58b0  M.NIITANI......2
	defb 033h,000h,032h,034h,0ffh,057h,000h,049h,053h,048h,049h,04dh,041h,052h,055h,000h	; 58c0  3.24.W.ISHIMARU.
	defb 007h,007h,007h,000h,032h,035h,0ffh,053h,000h,04dh,049h,059h,041h,04bh,045h,000h	; 58d0  ....25.S.MIYAKE.
	defb 000h,000h,007h,007h,007h,000h,032h,036h,0ffh,04bh,000h,04fh,04fh,054h,041h,04eh	; 58e0  ......26.K.OOTAN
	defb 049h,000h,000h,000h,007h,007h,007h,000h,034h,038h,000h,034h,039h,0ffh,052h,000h	; 58f0  I.......48.49.R.
	defb 054h,041h,04bh,049h,04dh,04fh,054h,04fh,000h,007h,007h,007h,000h,032h,037h,000h	; 5900  TAKIMOTO.....27.
	defb 007h,007h,007h,000h,034h,037h,000h,035h,030h,0ffh	; 5910  ....47.50.

; ======================================================================
; CODIGO 0x591a..0x5a47  (301 bytes)
; ======================================================================


creditos_viejos:		; Seis instrucciones detras de los creditos que nadie llama
	call vdp_con_avisos		;591a   ; con avisos del VDP
	ei			;591d   ; espera un cuadro
	halt			;591e
	di			;591f   ; sin interrupciones
	call vdp_sin_avisos		;5920   ; y sin avisos
	ret			;5923
segunda_mitad:		; Pone la segunda mitad del cartucho en 0x8000
	ld e,001h		;5924   ; la pagina 1, donde esta el programa
	call ranura_de_la_pagina		;5926   ; en que ranura esta
	ld hl,08000h		;5929   ; y la misma para la pagina 2
	jp 00024h		;592c   ; BIOS ENASLT - Switches to specified slot and page definitively
ranura_de_la_pagina:		; A = ranura de la pagina E, con su ampliacion
	inc e			;592f
	push de			;5930
	call 00138h		;5931   ; BIOS RSLREG - Reads the primary slot register | las cuatro ranuras, dos bits cada una
	pop de			;5934
	rlca			;5935
	rlca			;5936
	ld b,e			;5937
corre_ranura:
	rrca			;5938
	rrca			;5939
	djnz corre_ranura		;593a
	and 003h		;593c
	ld c,a			;593e
	ld b,000h		;593f
	ld hl,0fcc1h		;5941   ; esta ampliada?
	add hl,bc			;5944
	or (hl)			;5945
	ret p			;5946   ; no: con esto basta
	ld c,a			;5947
	inc hl			;5948
	inc hl			;5949
	inc hl			;594a
	inc hl			;594b
	ld a,(hl)			;594c   ; el registro de la ampliacion
	rlca			;594d
	rlca			;594e
corre_ampliacion:
	dec e			;594f
	jr z,junta_ranura		;5950
	rrca			;5952
	rrca			;5953
	jr corre_ampliacion		;5954
junta_ranura:
	and 00ch		;5956
	or c			;5958
	ret			;5959
mueve_guardias:		; En una vuelta los tres primeros y en la otra los dos ultimos
	ld a,(0e70eh)		;595a   ; que mitad de los guardias toca en esta vuelta
	and a			;595d
	jr z,mitad_de_dos		;595e   ; toca la segunda mitad
	ld hl,05a47h		;5960   ; la tabla de los tres primeros
	ld b,003h		;5963
	xor a			;5965
	ld (0e70eh),a		;5966   ; que mitad de los guardias toca en esta vuelta
	ld c,a			;5969
	jr mueve_guardia		;596a
mitad_de_dos:
	ld hl,05a8fh		;596c   ; la de los dos ultimos
	ld b,002h		;596f
	ld a,003h		;5971   ; que son el 3 y el 4
	ld (0e70eh),a		;5973   ; que mitad de los guardias toca en esta vuelta
	ld c,000h		;5976
mueve_guardia:		; Copia sus datos a la zona de trabajo, lo mueve y los devuelve
	ld a,(0e70eh)		;5978   ; que mitad de los guardias toca en esta vuelta
	add a,c			;597b
	ld (0e710h),a		;597c   ; numero del guardia que toca
	ld e,(hl)			;597f   ; el color: a cero, no hay guardia
	inc hl			;5980
	ld d,(hl)			;5981
	inc hl			;5982
	ld a,(de)			;5983
	and a			;5984
	jp z,otro_guardia_mas		;5985
	ld e,(hl)			;5988   ; fila
	inc hl			;5989
	ld d,(hl)			;598a
	inc hl			;598b
	ld a,(de)			;598c
	ld (0e700h),a		;598d   ; fila del guardia que toca
	ld e,(hl)			;5990   ; columna
	inc hl			;5991
	ld d,(hl)			;5992
	inc hl			;5993
	ld a,(de)			;5994
	ld (0e701h),a		;5995   ; columna del guardia que toca
	ld e,(hl)			;5998   ; lo que asoma hacia abajo
	inc hl			;5999
	ld d,(hl)			;599a
	inc hl			;599b
	ld a,(de)			;599c
	ld (0e702h),a		;599d   ; lo que asoma hacia abajo en su fila, de 0 a 9
	ld e,(hl)			;59a0   ; lo que asoma a la derecha
	inc hl			;59a1
	ld d,(hl)			;59a2
	inc hl			;59a3
	ld a,(de)			;59a4
	ld (0e703h),a		;59a5   ; lo que asoma a la derecha en su columna, de 0 a 7
	ld e,(hl)			;59a8   ; figura
	inc hl			;59a9
	ld d,(hl)			;59aa
	inc hl			;59ab
	ld a,(de)			;59ac
	ld (0e704h),a		;59ad   ; figura del guardia que toca
	ld e,(hl)			;59b0   ; tiempo en el hueco
	inc hl			;59b1
	ld d,(hl)			;59b2
	inc hl			;59b3
	ld a,(de)			;59b4
	ld (0e70fh),a		;59b5   ; cuanto le queda al guardia metido en el hueco
	ld e,(hl)			;59b8   ; lleva oro
	inc hl			;59b9
	ld d,(hl)			;59ba
	inc hl			;59bb
	ld a,(de)			;59bc
	ld (0e725h),a		;59bd   ; 1 si el guardia que toca lleva oro
	ld e,(hl)			;59c0   ; le cierran el paso
	inc hl			;59c1
	ld d,(hl)			;59c2
	inc hl			;59c3
	ld a,(de)			;59c4
	ld (0e716h),a		;59c5   ; 1 si otro guardia le cierra el paso
	ld e,(hl)			;59c8   ; viene de trepar
	inc hl			;59c9
	ld d,(hl)			;59ca
	inc hl			;59cb
	ld a,(de)			;59cc
	ld (0e731h),a		;59cd   ; 1 si viene de trepar
	ld e,(hl)			;59d0   ; Y
	inc hl			;59d1
	ld d,(hl)			;59d2
	inc hl			;59d3
	ld a,(de)			;59d4
	ld (0e737h),a		;59d5   ; Y del guardia que toca, en puntos
	ld e,(hl)			;59d8   ; X
	inc hl			;59d9
	ld d,(hl)			;59da
	ld a,(de)			;59db
	ld (0e738h),a		;59dc   ; X del guardia que toca, en puntos
	push bc			;59df
	push hl			;59e0
	call piensa_guardia		;59e1   ; lo mueve
	pop hl			;59e4
	pop bc			;59e5
	ld d,(hl)			;59e6   ; y todo de vuelta, en orden contrario
	dec hl			;59e7
	ld e,(hl)			;59e8
	dec hl			;59e9
	ld a,(0e738h)		;59ea   ; X del guardia que toca, en puntos
	ld (de),a			;59ed
	ld d,(hl)			;59ee
	dec hl			;59ef
	ld e,(hl)			;59f0
	dec hl			;59f1
	ld a,(0e737h)		;59f2   ; Y del guardia que toca, en puntos
	ld (de),a			;59f5
	ld d,(hl)			;59f6
	dec hl			;59f7
	ld e,(hl)			;59f8
	dec hl			;59f9
	ld a,(0e731h)		;59fa   ; 1 si viene de trepar
	ld (de),a			;59fd
	ld d,(hl)			;59fe
	dec hl			;59ff
	ld e,(hl)			;5a00
	dec hl			;5a01
	ld a,(0e716h)		;5a02   ; 1 si otro guardia le cierra el paso
	ld (de),a			;5a05
	ld d,(hl)			;5a06
	dec hl			;5a07
	ld e,(hl)			;5a08
	dec hl			;5a09
	ld a,(0e725h)		;5a0a   ; 1 si el guardia que toca lleva oro
	ld (de),a			;5a0d
	ld d,(hl)			;5a0e
	dec hl			;5a0f
	ld e,(hl)			;5a10
	dec hl			;5a11
	ld a,(0e70fh)		;5a12   ; cuanto le queda al guardia metido en el hueco
	ld (de),a			;5a15
	ld d,(hl)			;5a16
	dec hl			;5a17
	ld e,(hl)			;5a18
	dec hl			;5a19
	ld a,(0e704h)		;5a1a   ; figura del guardia que toca
	ld (de),a			;5a1d
	ld d,(hl)			;5a1e
	dec hl			;5a1f
	ld e,(hl)			;5a20
	dec hl			;5a21
	ld a,(0e703h)		;5a22   ; lo que asoma a la derecha en su columna, de 0 a 7
	ld (de),a			;5a25
	ld d,(hl)			;5a26
	dec hl			;5a27
	ld e,(hl)			;5a28
	dec hl			;5a29
	ld a,(0e702h)		;5a2a   ; lo que asoma hacia abajo en su fila, de 0 a 9
	ld (de),a			;5a2d
	ld d,(hl)			;5a2e
	dec hl			;5a2f
	ld e,(hl)			;5a30
	dec hl			;5a31
	ld a,(0e701h)		;5a32   ; columna del guardia que toca
	ld (de),a			;5a35
	ld d,(hl)			;5a36
	dec hl			;5a37
	ld e,(hl)			;5a38
	ld a,(0e700h)		;5a39   ; fila del guardia que toca
	ld (de),a			;5a3c
otro_guardia_mas:
	ld de,00016h		;5a3d   ; 22 bytes por guardia
	add hl,de			;5a40
	inc c			;5a41
	dec b			;5a42
	jp nz,mueve_guardia		;5a43
	ret			;5a46

; ----------------------------------------------------------------------
; DATOS datos_de_cada_guardia: Once direcciones por guardia: color, fila,
;   columna, asomos, figura, hueco, oro, paso cerrado, trepar, Y y X
;   0x5a47..0x5abf  (120 bytes)
DATA_datos_de_cada_guardia:
	defb 05bh,0e8h,01ah,0e8h,01bh,0e8h,024h,0e8h,025h,0e8h,02eh,0e8h,017h,0e7h,026h,0e7h	; 5a47  [.....$.%.....&.
	defb 02bh,0e7h,032h,0e7h,010h,0e8h,011h,0e8h,05ch,0e8h,01ch,0e8h,01dh,0e8h,026h,0e8h	; 5a57  +.2.....\.....&.
	defb 027h,0e8h,02fh,0e8h,018h,0e7h,027h,0e7h,02ch,0e7h,033h,0e7h,012h,0e8h,013h,0e8h	; 5a67  './...'.,.3.....
	defb 05dh,0e8h,01eh,0e8h,01fh,0e8h,028h,0e8h,029h,0e8h,030h,0e8h,019h,0e7h,028h,0e7h	; 5a77  ].....(.).0...(.
	defb 02dh,0e7h,034h,0e7h,014h,0e8h,015h,0e8h,05eh,0e8h,020h,0e8h,021h,0e8h,02ah,0e8h	; 5a87  -.4.....^. .!.*.
	defb 02bh,0e8h,031h,0e8h,01ah,0e7h,029h,0e7h,02eh,0e7h,035h,0e7h,016h,0e8h,017h,0e8h	; 5a97  +.1...)...5.....
	defb 05fh,0e8h,022h,0e8h,023h,0e8h,02ch,0e8h,02dh,0e8h,032h,0e8h,01bh,0e7h,02ah,0e7h	; 5aa7  _.".#.,.-.2...*.
	defb 02fh,0e7h,036h,0e7h,018h,0e8h,019h,0e8h	; 5ab7  /.6.....

; ======================================================================
; CODIGO 0x5abf..0x5d79  (698 bytes)
; ======================================================================


piensa_guardia:
	xor a			;5abf
	ld (0e730h),a		;5ac0   ; 1 si esta pasando por encima de otro atrapado
	jp guardia_por_turno		;5ac3
quiza_coge_oro_al_trepar:
	ld a,(0e702h)		;5ac6   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 003h		;5ac9   ; solo en el centro de la fila
	jr z,quiza_coge_oro		;5acb
	ret			;5acd
quiza_coge_oro_al_andar:
	ld a,(0e702h)		;5ace   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 005h		;5ad1   ; bien puesto en su fila
	ret nz			;5ad3
quiza_coge_oro:
	ld a,(0e703h)		;5ad4   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 003h		;5ad7   ; y en el centro de la columna
	ret nz			;5ad9
	ld a,(0e725h)		;5ada   ; 1 si el guardia que toca lleva oro
	and a			;5add   ; ya lleva uno
	ret nz			;5ade
	ld a,(0e701h)		;5adf   ; columna del guardia que toca
	ld d,a			;5ae2
	ld a,(0e700h)		;5ae3   ; fila del guardia que toca
	ld e,a			;5ae6
	call casilla_del_mapa		;5ae7
	ld a,(hl)			;5aea   ; lo que hay en ella
	cp 007h		;5aeb   ; hay oro
	ret nz			;5aed
	ld a,r		;5aee   ; el azar: 96 de cada 128 veces lo coge
	cp 060h		;5af0
	ret nc			;5af2
	ld a,001h		;5af3
	ld (0e725h),a		;5af5   ; 1 si el guardia que toca lleva oro
	xor a			;5af8
	ld (hl),a			;5af9   ; la casilla queda vacia
	push de			;5afa
	call vdp_sin_avisos		;5afb
	pop de			;5afe
	xor a			;5aff
	call pinta		;5b00   ; tambien en la pantalla
	call vdp_con_avisos		;5b03
	ret			;5b06
guardia_por_turno:
	ld hl,0e720h		;5b07   ; lo que falta para que reaparezca cada guardia
	ld a,(0e710h)		;5b0a   ; cuanto le falta para reaparecer
	ld c,a			;5b0d
	ld b,000h		;5b0e
	add hl,bc			;5b10
	ld a,(hl)			;5b11
	and a			;5b12
	jr z,guardia_vivo		;5b13
	cp 001h		;5b15   ; justo ahora
	jr nz,reapareciendo		;5b17
	jr ya_ha_vuelto		;5b19
espera_a_que_haya_sitio:		; Si otro guardia esta en esa casilla, no baja la cuenta
	push hl			;5b1b
	ld a,(0e710h)		;5b1c   ; numero del guardia que toca
	ld c,a			;5b1f
	ld b,000h		;5b20
	ld a,(0e701h)		;5b22   ; columna del guardia que toca
	ld d,a			;5b25
	ld hl,0e81ah		;5b26   ; las casillas de los guardias
mira_otro_reaparecido:
	ld a,b			;5b29
	cp c			;5b2a
	jr z,siguiente_reaparecido		;5b2b
	ld e,(hl)			;5b2d
	ld a,(0e91eh)		;5b2e   ; fila en la que reaparece
	cp e			;5b31
	jr z,mira_su_columna		;5b32
siguiente_reaparecido:
	inc hl			;5b34
	inc hl			;5b35
	inc b			;5b36
	ld a,(0e873h)		;5b37   ; el doble de los guardias que hay
	srl a		;5b3a
	cp b			;5b3c
	jr nz,mira_otro_reaparecido		;5b3d
	pop hl			;5b3f
	jr un_turno_menos		;5b40
mira_su_columna:
	push bc			;5b42   ; ese tambien esta reapareciendo?
	push hl			;5b43
	ld c,b			;5b44
	ld b,000h		;5b45
	ld hl,0e720h		;5b47   ; lo que falta para que reaparezca cada guardia
	add hl,bc			;5b4a
	ld a,(hl)			;5b4b
	pop hl			;5b4c
	pop bc			;5b4d
	and a			;5b4e
	jr nz,siguiente_reaparecido		;5b4f
	inc hl			;5b51
	ld a,(hl)			;5b52
	dec hl			;5b53
	cp d			;5b54
	jr nz,siguiente_reaparecido		;5b55
	pop hl			;5b57
	ret			;5b58
ya_ha_vuelto:
	xor a			;5b59
	ld (0e70fh),a		;5b5a   ; cuanto le queda al guardia metido en el hueco
	ld (hl),a			;5b5d
	call lo_que_hacia		;5b5e
	xor a			;5b61
	ld (hl),a			;5b62
	ld a,044h		;5b63
	ld (0e704h),a		;5b65   ; la figura de caer
	ret			;5b68
reapareciendo:
	cp 00fh		;5b69   ; la primera mitad del tiempo, una figura
	jr nc,recien_enterrado		;5b6b
	ld a,004h		;5b6d   ; y la segunda, otra
	ld (0e704h),a		;5b6f   ; figura del guardia que toca
	jr a_esperar		;5b72
recien_enterrado:
	cp 01eh		;5b74
	jr nz,figura_enterrado		;5b76
	ld de,0004bh		;5b78   ; 75 puntos por enterrarlo
	call suma_puntos		;5b7b
	dec (hl)			;5b7e
figura_enterrado:
	xor a			;5b7f
	ld (0e704h),a		;5b80   ; figura del guardia que toca
a_esperar:
	jp espera_a_que_haya_sitio		;5b83
un_turno_menos:
	dec (hl)			;5b86
	ret			;5b87
guardia_vivo:
	push hl			;5b88
	ld a,(0e701h)		;5b89   ; columna del guardia que toca
	ld d,a			;5b8c
	ld a,(0e700h)		;5b8d   ; fila del guardia que toca
	ld e,a			;5b90
	call casilla_del_mapa		;5b91   ; que hay en su casilla
	ld a,(hl)			;5b94   ; lo que hay en ella
	pop hl			;5b95
	cp 002h		;5b96   ; ladrillo: el hueco se le ha cerrado encima
	jr nz,le_cerraban_el_paso		;5b98
	ld a,01eh		;5b9a   ; 30 turnos
	ld (hl),a			;5b9c
	call columna_al_azar		;5b9d   ; reaparece arriba, en una columna libre
	ld hl,0e701h		;5ba0   ; columna del guardia que toca
	ld (hl),a			;5ba3
	ld a,c			;5ba4
	ld (0e700h),a		;5ba5   ; fila del guardia que toca
	ld bc,0e738h		;5ba8   ; a puntos de pantalla
	call a_puntos		;5bab
	ld a,050h		;5bae
	ld (0e704h),a		;5bb0   ; figura del guardia que toca
	ld a,(0e725h)		;5bb3   ; 1 si el guardia que toca lleva oro
	and a			;5bb6   ; llevaba oro?
	ret z			;5bb7
	xor a			;5bb8
	ld (0e725h),a		;5bb9   ; 1 si el guardia que toca lleva oro
	ld hl,(0e941h)		;5bbc   ; cuenta como cogido
	dec hl			;5bbf
	ld (0e941h),hl		;5bc0   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	ret			;5bc3
le_cerraban_el_paso:
	ld a,(0e716h)		;5bc4   ; 1 si otro guardia le cierra el paso
	and a			;5bc7
	jr z,a_medio_paso		;5bc8   ; no: que decida
	xor a			;5bca
	ld (0e716h),a		;5bcb   ; 1 si otro guardia le cierra el paso
	jp guardia_que_pisa		;5bce
a_medio_paso:
	call lo_que_hacia		;5bd1
	ld a,(hl)			;5bd4
	push af			;5bd5
	and a			;5bd6   ; quieto: decide
	jr z,puede_decidir		;5bd7
	cp 003h		;5bd9   ; subiendo o bajando?
	jr nc,a_medio_paso_vertical		;5bdb
	ld a,(0e703h)		;5bdd   ; centrado en la columna, puede cambiar de idea
	cp 003h		;5be0
	jr z,puede_decidir		;5be2
	cp 002h		;5be4
	jr z,puede_decidir		;5be6
	pop af			;5be8
	jp hazlo		;5be9   ; si no, sigue como iba
a_medio_paso_vertical:
	ld a,(0e702h)		;5bec   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 005h		;5bef   ; centrado en la fila, puede cambiar de idea
	jr z,puede_decidir		;5bf1
	cp 004h		;5bf3
	jr z,puede_decidir		;5bf5
	pop af			;5bf7
	jp hazlo		;5bf8   ; si no, sigue como iba
puede_decidir:
	pop af			;5bfb
guardia_que_pisa:
	ld a,(0e700h)		;5bfc   ; fila del guardia que toca
	ld e,a			;5bff
	ld a,(0e701h)		;5c00   ; columna del guardia que toca
	ld d,a			;5c03
	call casilla_del_mapa		;5c04   ; la suya
	ld a,(hl)			;5c07   ; lo que hay en ella
	ld b,a			;5c08
	ld a,(0e731h)		;5c09   ; si viene de trepar, no cae
	and a			;5c0c
	jr nz,casillas_que_no_sostienen		;5c0d
	ld a,b			;5c0f
	cp 0ffh		;5c10   ; esta dentro de un hueco
	jp z,en_un_hueco		;5c12
mira_el_fondo:
	ld a,(0e700h)		;5c15   ; fila del guardia que toca
	cp 00fh		;5c18   ; en la ultima fila no se cae
	jp nz,mira_su_casilla_g		;5c1a
	ld a,(0e702h)		;5c1d   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 004h		;5c20
	jp z,decide		;5c22
	cp 005h		;5c25
	jp z,decide		;5c27
mira_su_casilla_g:
	ld a,(hl)			;5c2a   ; lo que hay en ella
	cp 0ffh		;5c2b   ; un hueco
	jr z,mira_debajo		;5c2d
casillas_que_no_sostienen:
	ld a,(hl)			;5c2f   ; lo que hay en ella
	cp 001h		;5c30   ; ladrillo falso
	jr z,mira_debajo		;5c32
	and a			;5c34   ; nada
	jr z,mira_debajo		;5c35
	cp 007h		;5c37   ; oro
	jr z,mira_debajo		;5c39
	cp 004h		;5c3b   ; una cuerda lo sostiene solo si esta a su altura
	jr nz,sostenido		;5c3d
	ld a,(0e702h)		;5c3f   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 004h		;5c42
	jr z,sostenido		;5c44
	cp 005h		;5c46
	jr nz,mira_debajo		;5c48
sostenido:
	jp decide		;5c4a
mira_debajo:
	ld de,00020h		;5c4d
	add hl,de			;5c50
	ld a,(hl)			;5c51   ; lo que hay en ella
	and a			;5c52   ; nada debajo
	jr z,cae_si_hay_sitio		;5c53
	cp 001h		;5c55   ; ladrillo falso
	jr z,cae_si_hay_sitio		;5c57
	cp 004h		;5c59   ; cuerda
	jr z,cae_si_hay_sitio		;5c5b
	cp 007h		;5c5d   ; oro
	jr z,cae_si_hay_sitio		;5c5f
	ld b,a			;5c61
	ld a,(0e731h)		;5c62   ; 1 si viene de trepar
	and a			;5c65
	jp nz,decide		;5c66
	ld a,b			;5c69
	cp 0ffh		;5c6a   ; un hueco: cae en el
	jr z,cae_en_el_hueco		;5c6c
	ld a,(0e702h)		;5c6e   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 005h		;5c71   ; y si no, hasta que este centrado
	jr nz,cae_si_hay_sitio		;5c73
	jp decide		;5c75
cae_en_el_hueco:
	ld a,(0e70fh)		;5c78   ; cuanto le queda al guardia metido en el hueco
	and a			;5c7b   ; ya esta atrapado
	jr z,entra_en_el_hueco		;5c7c
	jp decide		;5c7e
cae_si_hay_sitio:
	ld bc,guardia_cae		;5c81   ; la rutina de caer
	jp baja_si_puede		;5c84   ; pero antes, mirar si hay otro guardia
guardia_cae:
	call centra_columna_guardia		;5c87
	call lo_que_hacia		;5c8a
	xor a			;5c8d
	ld (hl),a			;5c8e
	ld (0e731h),a		;5c8f   ; 1 si viene de trepar
	ld a,(0e700h)		;5c92   ; fila del guardia que toca
	cp 00fh		;5c95   ; en la ultima fila, no mas de la mitad
	jr nz,guardia_cae_un_paso		;5c97
	ld a,(0e702h)		;5c99   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 005h		;5c9c
	jr nc,figura_de_caer_g		;5c9e
guardia_cae_un_paso:
	ld hl,0e737h		;5ca0   ; Y del guardia que toca, en puntos
	inc (hl)			;5ca3   ; dos puntos abajo
	inc (hl)			;5ca4
	call quiza_coge_oro_al_trepar		;5ca5   ; de paso puede coger oro
figura_de_caer_g:
	ld a,044h		;5ca8   ; los brazos en alto
	ld (0e704h),a		;5caa   ; figura del guardia que toca
	ret			;5cad
entra_en_el_hueco:
	ld bc,guardia_baja_al_hueco		;5cae   ; la rutina, para despues de mirar si hay otro
	jp baja_si_puede		;5cb1
guardia_baja_al_hueco:
	ld a,(0e716h)		;5cb4   ; 1 si otro guardia le cierra el paso
	and a			;5cb7
	jr nz,baja_al_hueco_sigue		;5cb8
	call centra_columna_guardia		;5cba   ; centrado en la columna
baja_al_hueco_sigue:
	xor a			;5cbd
	call lo_que_hacia		;5cbe
	ld (hl),a			;5cc1
	jr baja_dos_puntos		;5cc2
atrapado:
	ld a,(0e725h)		;5cc4   ; 1 si el guardia que toca lleva oro
	and a			;5cc7   ; llevaba oro?
	jr z,cuenta_atrapado		;5cc8
	xor a			;5cca
	ld (0e725h),a		;5ccb   ; 1 si el guardia que toca lleva oro
	ld a,(0e700h)		;5cce   ; fila del guardia que toca
	ld e,a			;5cd1
	dec e			;5cd2   ; lo suelta en la casilla de encima
	ld a,(0e701h)		;5cd3   ; columna del guardia que toca
	ld d,a			;5cd6
	call casilla_del_mapa		;5cd7   ; la de encima
	ld a,(hl)			;5cda   ; lo que hay en ella
	cp 007h		;5cdb   ; si ya habia uno, el suyo se pierde
	jr nz,suelta_el_oro		;5cdd
	push hl			;5cdf
	ld hl,(0e941h)		;5ce0   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	dec hl			;5ce3   ; y cuenta como cogido
	ld (0e941h),hl		;5ce4   ; oro que queda; 0xFFFF cuando ya han salido las escaleras
	pop hl			;5ce7
	jr cuenta_atrapado		;5ce8
suelta_el_oro:
	ld a,007h		;5cea   ; no mira que habia: si era una cuerda, desaparece
	ld (hl),a			;5cec
	push de			;5ced
	call vdp_sin_avisos		;5cee   ; el VDP, sin avisos
	pop de			;5cf1
	ld a,007h		;5cf2   ; a la pantalla
	call pinta		;5cf4
	call vdp_con_avisos		;5cf7   ; y con avisos
cuenta_atrapado:
	ld a,0ffh		;5cfa
	ld (0e87eh),a		;5cfc   ; tono del sonido de guardia atrapado
	ld a,(0e8a3h)		;5cff   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	set 5,a		;5d02   ; el sonido de guardia atrapado
	ld (0e8a3h),a		;5d04   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld a,023h		;5d07   ; 35 turnos dentro
	ld (0e70fh),a		;5d09   ; cuanto le queda al guardia metido en el hueco
	ld de,0004bh		;5d0c   ; 75 puntos
	call suma_puntos		;5d0f
	xor a			;5d12
	call lo_que_hacia		;5d13
	ld (hl),a			;5d16
	ret			;5d17
baja_dos_puntos:
	ld a,(0e700h)		;5d18   ; fila del guardia que toca
	cp 00fh		;5d1b   ; la ultima fila
	jr nz,baja_un_paso_g		;5d1d
	ld a,(0e702h)		;5d1f   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 005h		;5d22
	jr nc,figura_de_caer_g2		;5d24
baja_un_paso_g:
	ld hl,0e737h		;5d26   ; Y del guardia que toca, en puntos
	inc (hl)			;5d29   ; dos puntos
	inc (hl)			;5d2a
	call quiza_coge_oro_al_trepar		;5d2b
figura_de_caer_g2:
	ld a,044h		;5d2e
	ld (0e704h),a		;5d30   ; figura del guardia que toca
	ret			;5d33
en_un_hueco:
	ld a,(0e70fh)		;5d34   ; cuanto le queda al guardia metido en el hueco
	and a			;5d37   ; ya atrapado
	jp nz,cuenta_en_el_hueco		;5d38
	push hl			;5d3b
	call lo_que_hacia		;5d3c
	ld a,(hl)			;5d3f
	pop hl			;5d40
	cp 004h		;5d41   ; pasando por una cuerda, o quieto
	jr z,llega_al_fondo		;5d43
	and a			;5d45
	jr nz,lo_cruza		;5d46
llega_al_fondo:
	ld a,(0e702h)		;5d48   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 005h		;5d4b   ; cuando llega al centro
	jp z,atrapado		;5d4d
lo_cruza:
	ld a,001h		;5d50   ; iba de lado: lo cruza por encima
	ld (0e730h),a		;5d52   ; 1 si esta pasando por encima de otro atrapado
	jp mira_el_fondo		;5d55
cuenta_en_el_hueco:
	ld a,(0e70fh)		;5d58   ; cuanto le queda al guardia metido en el hueco
	cp 001h		;5d5b   ; ultimo turno: sale
	jp z,decide		;5d5d
	cp 008h		;5d60   ; los siete ultimos los pasa moviendose
	jr c,patalea		;5d62
	dec a			;5d64
	ld (0e70fh),a		;5d65   ; cuanto le queda al guardia metido en el hueco
	ret			;5d68
patalea:
	dec a			;5d69
	ld (0e70fh),a		;5d6a   ; cuanto le queda al guardia metido en el hueco
	ld hl,05d79h		;5d6d   ; las figuras de intentarlo
	ld c,a			;5d70
	ld b,000h		;5d71
	add hl,bc			;5d73
	ld a,(hl)			;5d74
	ld (0e704h),a		;5d75   ; figura del guardia que toca
	ret			;5d78

; ----------------------------------------------------------------------
; DATOS figuras_de_patalear
;   0x5d79..0x5d82  (9 bytes)
DATA_figuras_de_patalear:
	defb 038h,03ch,040h,038h,03ch,040h,038h,03ch,040h	; 5d79  8<@8<@8<@

; ======================================================================
; CODIGO 0x5d82..0x5ee0  (350 bytes)
; ======================================================================


figura_del_guardia_b:		; A = figura del guardia que se compara
	push de			;5d82
	push hl			;5d83
	ld a,005h		;5d84   ; cinco menos lo que lleva la cuenta: su numero
	sub b			;5d86
	ld hl,0e82eh		;5d87   ; figura de cada guardia
	ld e,a			;5d8a
	ld d,000h		;5d8b
	add hl,de			;5d8d   ; la lista de figuras
	ld a,(hl)			;5d8e
	pop hl			;5d8f
	pop de			;5d90
	ret			;5d91
sitio_del_guardia:		; D, E = X e Y del guardia que toca
	ld a,(0e710h)		;5d92   ; numero del guardia que toca
	ld c,a			;5d95
	sla c		;5d96
	ld b,000h		;5d98
	ld hl,0e810h		;5d9a   ; Y y X de los guardias, en puntos
	add hl,bc			;5d9d
	ld e,(hl)			;5d9e
	inc hl			;5d9f
	ld d,(hl)			;5da0
	ret			;5da1
paso_libre_izquierda:		; Si hay otro guardia a menos de nueve puntos, no pasa
	push hl			;5da2
	call sitio_del_guardia		;5da3   ; donde esta el
	ld b,005h		;5da6   ; los cinco
	ld hl,0e810h		;5da8   ; Y y X de los guardias, en puntos
libre_izq_otro:
	ld c,(hl)			;5dab
	ld a,e			;5dac
	sub c			;5dad
	cp 008h		;5dae   ; a la misma altura?
	jr c,libre_izq_cerca		;5db0
	ld a,c			;5db2
	sub e			;5db3
	cp 009h		;5db4
	jr c,libre_izq_cerca		;5db6
libre_izq_siguiente:
	inc hl			;5db8
	inc hl			;5db9
	djnz libre_izq_otro		;5dba
	pop hl			;5dbc
	ret			;5dbd
libre_izq_cerca:
	inc hl			;5dbe
	ld c,(hl)			;5dbf
	ld a,d			;5dc0
	sub c			;5dc1
	jr z,libre_izq_no_es		;5dc2   ; es el mismo
	cp 009h		;5dc4   ; a nueve puntos o mas
	jr c,libre_izq_vivo		;5dc6
libre_izq_no_es:
	dec hl			;5dc8
	jr libre_izq_siguiente		;5dc9
libre_izq_vivo:
	call figura_del_guardia_b		;5dcb
	cp 005h		;5dce   ; uno que reaparece no estorba
	jr c,libre_izq_no_es		;5dd0
	jr cerrado_el_paso		;5dd2   ; cerrado
paso_libre_derecha:
	push hl			;5dd4
	call sitio_del_guardia		;5dd5   ; donde esta el
	ld b,005h		;5dd8   ; los cinco
	ld hl,0e810h		;5dda   ; Y y X de los guardias, en puntos
libre_dcha_otro:
	ld c,(hl)			;5ddd
	ld a,e			;5dde
	sub c			;5ddf
	cp 008h		;5de0   ; a la misma altura?
	jr c,libre_dcha_cerca		;5de2
	ld a,c			;5de4
	sub e			;5de5
	cp 009h		;5de6
	jr c,libre_dcha_cerca		;5de8
libre_dcha_siguiente:
	inc hl			;5dea
	inc hl			;5deb
	djnz libre_dcha_otro		;5dec
	pop hl			;5dee
	ret			;5def
libre_dcha_cerca:
	inc hl			;5df0
	ld a,(hl)			;5df1
	sub d			;5df2
	jr z,libre_dcha_no_es		;5df3   ; es el mismo
	cp 009h		;5df5   ; a nueve puntos o mas
	jr c,libre_dcha_vivo		;5df7
libre_dcha_no_es:
	dec hl			;5df9
	jr libre_dcha_siguiente		;5dfa
libre_dcha_vivo:
	call figura_del_guardia_b		;5dfc
	cp 005h		;5dff   ; uno que reaparece no estorba
	jr c,libre_dcha_no_es		;5e01
	jr cerrado_el_paso		;5e03   ; cerrado
paso_libre_arriba:
	push hl			;5e05
	call sitio_del_guardia		;5e06   ; donde esta el
	ld b,005h		;5e09   ; los cinco
	ld hl,0e811h		;5e0b   ; Y y X de los guardias, en puntos
libre_arriba_otro:
	ld c,(hl)			;5e0e
	ld a,d			;5e0f
	sub c			;5e10
	cp 008h		;5e11   ; en la misma columna?
	jr c,libre_arriba_cerca		;5e13
	ld a,c			;5e15
	sub d			;5e16
	cp 008h		;5e17
	jr c,libre_arriba_cerca		;5e19
libre_arriba_siguiente:
	inc hl			;5e1b
	inc hl			;5e1c
	djnz libre_arriba_otro		;5e1d
	pop hl			;5e1f
	ret			;5e20
libre_arriba_cerca:
	dec hl			;5e21
	ld c,(hl)			;5e22
	ld a,e			;5e23
	and a			;5e24
	sbc a,c			;5e25
	jr z,libre_arriba_no_es		;5e26   ; es el mismo
	cp 00ah		;5e28   ; a diez puntos o mas
	jr c,libre_arriba_vivo		;5e2a
libre_arriba_no_es:
	inc hl			;5e2c
	jr libre_arriba_siguiente		;5e2d
libre_arriba_vivo:
	call figura_del_guardia_b		;5e2f
	cp 005h		;5e32   ; uno que reaparece no estorba
	jr c,libre_arriba_no_es		;5e34
cerrado_el_paso:
	jr se_queda_esperando		;5e36
baja_si_puede:		; Mira si hay otro debajo y, si no, salta a la rutina de BC
	push hl			;5e38
	push bc			;5e39
	call sitio_del_guardia		;5e3a   ; donde esta el
	ld b,005h		;5e3d   ; los cinco
	ld hl,0e811h		;5e3f   ; Y y X de los guardias, en puntos
baja_otro:
	ld c,(hl)			;5e42
	ld a,d			;5e43
	sub c			;5e44
	cp 007h		;5e45   ; en la misma columna?
	jr c,baja_cerca		;5e47
	ld a,c			;5e49
	sub d			;5e4a
	cp 007h		;5e4b
	jr c,baja_cerca		;5e4d
baja_siguiente:
	inc hl			;5e4f
	inc hl			;5e50
	djnz baja_otro		;5e51
	pop hl			;5e53
	pop de			;5e54   ; la direccion que vino en BC
	jp (hl)			;5e55   ; a ella
baja_cerca:
	dec hl			;5e56
	ld a,(hl)			;5e57
	sub e			;5e58
	jr z,baja_no_es		;5e59   ; es el mismo
	cp 00bh		;5e5b   ; a once puntos o mas
	jr c,baja_ocupado		;5e5d
baja_no_es:
	inc hl			;5e5f
	jr baja_siguiente		;5e60
baja_ocupado:
	call figura_del_guardia_b		;5e62
	cp 005h		;5e65   ; uno que reaparece no estorba
	jr c,baja_no_es		;5e67
	pop bc			;5e69
	ld hl,05cb4h		;5e6a   ; que se queria hacer?
	and a			;5e6d
	sbc hl,bc		;5e6e
	jr z,decide_y_sale		;5e70   ; bajar a un hueco: mejor decidir otra cosa
	ld hl,05c87h		;5e72
	and a			;5e75
	sbc hl,bc		;5e76
	jr z,de_pie_encima		;5e78   ; caer: igual, como si ya hubiera llegado
	ld hl,060f4h		;5e7a
	and a			;5e7d
	sbc hl,bc		;5e7e
	jr z,baja_por_escalera_ocupada		;5e80   ; bajar por una escalera
se_queda_esperando:
	pop hl			;5e82
	ld a,001h		;5e83
	ld (0e716h),a		;5e85   ; 1 si otro guardia le cierra el paso
	ret			;5e88
baja_por_escalera_ocupada:
	ld a,(0e701h)		;5e89   ; columna del guardia que toca
	ld d,a			;5e8c
	ld a,(0e700h)		;5e8d   ; fila del guardia que toca
	ld e,a			;5e90
	call casilla_del_mapa		;5e91
	ld a,(hl)			;5e94   ; lo que hay en ella
	cp 005h		;5e95   ; si esta en una escalera, sube
	jr nz,se_queda_esperando		;5e97
	pop hl			;5e99
	call lo_que_hacia		;5e9a
	ld a,003h		;5e9d
	ld (hl),a			;5e9f
	jr hazlo		;5ea0
de_pie_encima:
	ld a,005h		;5ea2   ; el otro le hace de suelo
	ld (0e702h),a		;5ea4   ; lo que asoma hacia abajo en su fila, de 0 a 9
decide_y_sale:
	pop hl			;5ea7
decide:
	ld a,(0e730h)		;5ea8   ; 1 si esta pasando por encima de otro atrapado
	and a			;5eab
	jr z,decide_de_nuevo		;5eac   ; cruzando un hueco, sigue como iba
	xor a			;5eae
	ld (0e730h),a		;5eaf   ; 1 si esta pasando por encima de otro atrapado
	call lo_que_hacia		;5eb2
	ld a,(hl)			;5eb5
	jr hazlo		;5eb6
decide_de_nuevo:
	ld a,(0e701h)		;5eb8   ; columna del guardia que toca
	ld d,a			;5ebb
	ld a,(0e700h)		;5ebc   ; fila del guardia que toca
	ld e,a			;5ebf
	call hacia_donde		;5ec0   ; hacia donde le conviene ir
hazlo:
	push af			;5ec3
	xor a			;5ec4
	ld (0e730h),a		;5ec5   ; 1 si esta pasando por encima de otro atrapado
	pop af			;5ec8
	call lo_que_hacia		;5ec9
	ld b,(hl)			;5ecc   ; cambia de idea?
	cp b			;5ecd
	call nz,quiza_suelta_oro		;5ece   ; al cambiar puede soltar el oro
	ld (hl),a			;5ed1
	ld hl,05ee0h		;5ed2   ; una rutina por cada cosa que puede hacer
	ld e,a			;5ed5
	sla e		;5ed6
	ld d,000h		;5ed8
	add hl,de			;5eda
	ld e,(hl)			;5edb
	inc hl			;5edc
	ld d,(hl)			;5edd
	ex de,hl			;5ede
	jp (hl)			;5edf   ; a ella

; ----------------------------------------------------------------------
; DATOS tabla_de_ordenes: Quieto, izquierda, derecha, sube, baja y sale del
;   hueco
;   0x5ee0..0x5eec  (12 bytes)
DATA_tabla_de_ordenes:
	defb 039h,05fh,041h,05fh,0cfh,05fh,05dh,060h,0c0h,060h,064h,060h	; 5ee0  9_A_._]`.`d`

; ======================================================================
; CODIGO 0x5eec..0x685b  (2415 bytes)
; ======================================================================


lo_que_hacia:		; HL = donde se guarda lo que hace este guardia
	push af			;5eec
	ld hl,0e711h		;5eed   ; lo que esta haciendo cada guardia
	ld a,(0e710h)		;5ef0   ; numero del guardia que toca
	ld e,a			;5ef3
	ld d,000h		;5ef4
	add hl,de			;5ef6
	pop af			;5ef7
	ret			;5ef8
quiza_suelta_oro:
	push af			;5ef9
	push hl			;5efa
	ld a,(0e725h)		;5efb   ; 1 si el guardia que toca lleva oro
	and a			;5efe   ; no lleva
	jr z,no_lo_suelta		;5eff
	ld a,r		;5f01   ; el azar
	cp 06eh		;5f03   ; 110 de cada 128 veces, lo suelta
	jr nc,no_lo_suelta		;5f05
	ld a,(0e701h)		;5f07   ; columna del guardia que toca
	ld d,a			;5f0a
	ld a,(0e700h)		;5f0b   ; fila del guardia que toca
	ld e,a			;5f0e
	call casilla_del_mapa		;5f0f   ; la suya
	ld a,(hl)			;5f12   ; lo que hay en ella
	and a			;5f13   ; si la casilla esta vacia
	jr nz,no_lo_suelta		;5f14
	push hl			;5f16
	push de			;5f17
	ld de,00020h		;5f18
	add hl,de			;5f1b
	pop de			;5f1c
	ld a,(hl)			;5f1d   ; lo que hay en ella
	pop hl			;5f1e
	and a			;5f1f   ; y hay algo debajo
	jr z,no_lo_suelta		;5f20
	xor a			;5f22
	ld (0e725h),a		;5f23   ; 1 si el guardia que toca lleva oro
	ld a,007h		;5f26   ; el oro, al suelo
	ld (hl),a			;5f28
	push de			;5f29
	call vdp_sin_avisos		;5f2a   ; el VDP, sin avisos
	pop de			;5f2d
	ld a,007h		;5f2e
	call pinta		;5f30
	call vdp_con_avisos		;5f33   ; y con avisos
no_lo_suelta:
	pop hl			;5f36
	pop af			;5f37
	ret			;5f38
guardia_quieto:
	xor a			;5f39
	ld (0e731h),a		;5f3a   ; 1 si viene de trepar
	ld (0e70fh),a		;5f3d   ; cuanto le queda al guardia metido en el hueco
fin_guardia:
	ret			;5f40
guardia_izquierda:
	xor a			;5f41
	ld (0e70fh),a		;5f42   ; cuanto le queda al guardia metido en el hueco
	ld (0e731h),a		;5f45   ; 1 si viene de trepar
	ld a,(0e701h)		;5f48   ; columna del guardia que toca
	ld d,a			;5f4b
	dec d			;5f4c
	ld a,(0e700h)		;5f4d   ; fila del guardia que toca
	ld e,a			;5f50
	call casilla_del_mapa		;5f51   ; la casilla de la izquierda
	ld a,(0e703h)		;5f54   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 002h		;5f57   ; en el centro de la columna mira si puede pasar
	jr z,izquierda_hay_paso		;5f59
	cp 003h		;5f5b
	jr nz,izquierda_libre		;5f5d
izquierda_hay_paso:
	ld a,(0e701h)		;5f5f   ; columna del guardia que toca
	cp 002h		;5f62   ; el borde del mapa
	jr z,fin_guardia_izquierda		;5f64
	ld a,(hl)			;5f66   ; lo que hay en ella
	cp 001h		;5f67   ; ladrillo falso: para ellos es pared
	jr z,fin_guardia_izquierda		;5f69
	cp 002h		;5f6b   ; ladrillo
	jr z,fin_guardia_izquierda		;5f6d
	cp 003h		;5f6f   ; piedra
	jr z,fin_guardia_izquierda		;5f71
izquierda_libre:
	call paso_libre_izquierda		;5f73   ; otro guardia en medio?
	ld a,(0e716h)		;5f76   ; 1 si otro guardia le cierra el paso
	and a			;5f79
	jr nz,fin_guardia_izquierda		;5f7a
	call centra_fila_guardia		;5f7c   ; se centra en la fila
	ld a,(0e702h)		;5f7f   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 004h		;5f82   ; y tiene que estar bien puesto en ella
	jr z,izquierda_dos_puntos		;5f84
	cp 005h		;5f86
	jr nz,fin_guardia_izquierda		;5f88
izquierda_dos_puntos:
	push hl			;5f8a
	ld hl,0e738h		;5f8b   ; X del guardia que toca, en puntos
	dec (hl)			;5f8e   ; dos puntos
	dec (hl)			;5f8f
	call quiza_coge_oro_al_andar		;5f90   ; de paso puede coger oro
	pop hl			;5f93
	inc hl			;5f94
	ld a,(hl)			;5f95
	cp 004h		;5f96   ; por una cuerda
	jr z,izquierda_por_cuerda		;5f98
	ld hl,0e83dh		;5f9a   ; figura de andar a la izquierda de cada guardia
	ld a,(0e710h)		;5f9d   ; numero del guardia que toca
	ld e,a			;5fa0
	ld d,000h		;5fa1
	add hl,de			;5fa3
	ld a,(hl)			;5fa4
	ld b,004h		;5fa5   ; la figura siguiente
	add a,b			;5fa7
	cp 01fh		;5fa8   ; tras la tercera, la primera
	jr c,izquierda_pon_figura		;5faa
	ld a,014h		;5fac
izquierda_pon_figura:
	ld (hl),a			;5fae
	ld (0e704h),a		;5faf   ; figura del guardia que toca
	jr fin_guardia_izquierda		;5fb2
izquierda_por_cuerda:
	ld hl,0e847h		;5fb4   ; figura de la cuerda a la izquierda de cada guardia
	ld a,(0e710h)		;5fb7   ; numero del guardia que toca
	ld e,a			;5fba
	ld d,000h		;5fbb
	add hl,de			;5fbd
	ld a,(hl)			;5fbe
	ld b,004h		;5fbf   ; la figura siguiente
	add a,b			;5fc1
	cp 037h		;5fc2   ; tras la tercera, la primera
	jr c,izquierda_pon_cuerda		;5fc4
	ld a,02ch		;5fc6
izquierda_pon_cuerda:
	ld (hl),a			;5fc8
	ld (0e704h),a		;5fc9   ; figura del guardia que toca
fin_guardia_izquierda:
	jp fin_guardia		;5fcc
guardia_derecha:
	xor a			;5fcf
	ld (0e70fh),a		;5fd0   ; cuanto le queda al guardia metido en el hueco
	ld (0e731h),a		;5fd3   ; 1 si viene de trepar
	ld a,(0e701h)		;5fd6   ; columna del guardia que toca
	ld d,a			;5fd9
	inc d			;5fda
	ld a,(0e700h)		;5fdb   ; fila del guardia que toca
	ld e,a			;5fde
	call casilla_del_mapa		;5fdf   ; la casilla de la derecha
	ld a,(0e703h)		;5fe2   ; lo que asoma a la derecha en su columna, de 0 a 7
	cp 002h		;5fe5   ; en el centro de la columna mira si puede pasar
	jr z,derecha_hay_paso		;5fe7
	cp 003h		;5fe9
	jr nz,derecha_libre		;5feb
derecha_hay_paso:
	ld a,(0e701h)		;5fed   ; columna del guardia que toca
	cp 01dh		;5ff0   ; el borde del mapa
	jr z,fin_guardia_derecha		;5ff2
	ld a,(hl)			;5ff4   ; lo que hay en ella
	cp 001h		;5ff5   ; ladrillo falso
	jr z,fin_guardia_derecha		;5ff7
	cp 002h		;5ff9   ; ladrillo
	jr z,fin_guardia_derecha		;5ffb
	cp 003h		;5ffd   ; piedra
	jr z,fin_guardia_derecha		;5fff
derecha_libre:
	call paso_libre_derecha		;6001   ; otro guardia en medio?
	ld a,(0e716h)		;6004   ; 1 si otro guardia le cierra el paso
	and a			;6007
	jr nz,fin_guardia_derecha		;6008
	call centra_fila_guardia		;600a   ; se centra en la fila
	ld a,(0e702h)		;600d   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 004h		;6010   ; y tiene que estar bien puesto en ella
	jr z,derecha_dos_puntos		;6012
	cp 005h		;6014
	jr nz,fin_guardia_derecha		;6016
derecha_dos_puntos:
	push hl			;6018
	ld hl,0e738h		;6019   ; X del guardia que toca, en puntos
	inc (hl)			;601c   ; dos puntos
	inc (hl)			;601d
	call quiza_coge_oro_al_andar		;601e   ; de paso puede coger oro
	pop hl			;6021
	dec hl			;6022
	ld a,(hl)			;6023
	cp 004h		;6024   ; por una cuerda
	jr z,derecha_por_cuerda		;6026
	ld hl,0e838h		;6028   ; figura de andar a la derecha de cada guardia
	ld a,(0e710h)		;602b   ; numero del guardia que toca
	ld e,a			;602e
	ld d,000h		;602f
	add hl,de			;6031
	ld a,(hl)			;6032
	ld b,004h		;6033   ; la figura siguiente
	add a,b			;6035
	cp 013h		;6036   ; tras la tercera, la primera
	jr c,derecha_pon_figura		;6038
	ld a,008h		;603a
derecha_pon_figura:
	ld (hl),a			;603c
	ld (0e704h),a		;603d   ; figura del guardia que toca
	jr fin_guardia_derecha		;6040
derecha_por_cuerda:
	ld hl,0e842h		;6042   ; figura de la cuerda a la derecha de cada guardia
	ld a,(0e710h)		;6045   ; numero del guardia que toca
	ld e,a			;6048
	ld d,000h		;6049
	add hl,de			;604b
	ld a,(hl)			;604c
	ld b,004h		;604d   ; la figura siguiente
	add a,b			;604f
	cp 02bh		;6050   ; tras la tercera, la primera
	jr c,derecha_pon_cuerda		;6052
	ld a,020h		;6054
derecha_pon_cuerda:
	ld (hl),a			;6056
	ld (0e704h),a		;6057   ; figura del guardia que toca
fin_guardia_derecha:
	jp fin_guardia		;605a
guardia_sube:
	xor a			;605d
	ld (0e70fh),a		;605e   ; cuanto le queda al guardia metido en el hueco
	ld (0e731h),a		;6061   ; 1 si viene de trepar
guardia_sale_del_hueco:		; Tambien sube, pero desde dentro
	ld a,(0e702h)		;6064   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 004h		;6067   ; centrado en la fila mira si puede
	jr z,sube_hay_paso		;6069
	cp 005h		;606b
	jr nz,sube_libre		;606d
sube_hay_paso:
	ld a,(0e700h)		;606f   ; fila del guardia que toca
	and a			;6072   ; la fila de arriba
	jp z,fin_guardia_sube		;6073
	ld e,a			;6076
	dec e			;6077
	ld a,(0e701h)		;6078   ; columna del guardia que toca
	ld d,a			;607b
	call casilla_del_mapa		;607c   ; la casilla de encima
	ld a,(hl)			;607f   ; lo que hay en ella
	cp 002h		;6080   ; ladrillo
	jr z,fin_guardia_sube		;6082
	cp 003h		;6084   ; piedra
	jr z,fin_guardia_sube		;6086
sube_libre:
	call paso_libre_arriba		;6088   ; otro guardia encima?
	ld a,(0e716h)		;608b   ; 1 si otro guardia le cierra el paso
	and a			;608e
	jr nz,fin_guardia_sube		;608f
	ld a,001h		;6091   ; mientras trepa no cae
	ld (0e731h),a		;6093   ; 1 si viene de trepar
	ld hl,0e737h		;6096   ; Y del guardia que toca, en puntos
	dec (hl)			;6099   ; dos puntos arriba
	dec (hl)			;609a
	call centra_columna_guardia		;609b
	call quiza_coge_oro_al_andar		;609e   ; de paso puede coger oro
	xor a			;60a1
	ld (0e70fh),a		;60a2   ; cuanto le queda al guardia metido en el hueco
figura_de_trepar_g:
	ld hl,0e833h		;60a5   ; figura de trepar de cada guardia
	ld a,(0e710h)		;60a8   ; numero del guardia que toca
	ld e,a			;60ab
	ld d,000h		;60ac
	add hl,de			;60ae
	ld a,(hl)			;60af
	ld b,004h		;60b0   ; la figura siguiente
	add a,b			;60b2
	cp 043h		;60b3   ; tras la tercera, la primera
	jr c,sube_pon_figura		;60b5
	ld a,038h		;60b7
sube_pon_figura:
	ld (hl),a			;60b9
	ld (0e704h),a		;60ba   ; figura del guardia que toca
fin_guardia_sube:
	jp fin_guardia		;60bd
guardia_baja:
	xor a			;60c0
	ld (0e70fh),a		;60c1   ; cuanto le queda al guardia metido en el hueco
	ld (0e731h),a		;60c4   ; 1 si viene de trepar
	ld a,(0e700h)		;60c7   ; fila del guardia que toca
	ld e,a			;60ca
	inc e			;60cb
	ld a,(0e701h)		;60cc   ; columna del guardia que toca
	ld d,a			;60cf
	call casilla_del_mapa		;60d0   ; la casilla de debajo
	ld a,(0e702h)		;60d3   ; lo que asoma hacia abajo en su fila, de 0 a 9
	cp 004h		;60d6   ; centrado en la fila mira si puede
	jr z,baja_hay_paso		;60d8
	cp 005h		;60da
	jr nz,baja_libre		;60dc
baja_hay_paso:
	ld a,(0e700h)		;60de   ; fila del guardia que toca
	cp 00fh		;60e1   ; la ultima fila
	jr z,fin_guardia_baja		;60e3
	ld a,(hl)			;60e5   ; lo que hay en ella
	cp 002h		;60e6   ; ladrillo
	jr z,fin_guardia_baja		;60e8
	cp 003h		;60ea   ; piedra
	jr z,fin_guardia_baja		;60ec
baja_libre:
	ld bc,guardia_baja_un_paso		;60ee   ; la rutina, para despues de mirar si hay otro
	jp baja_si_puede		;60f1
guardia_baja_un_paso:
	ld hl,0e737h		;60f4   ; Y del guardia que toca, en puntos
	inc (hl)			;60f7   ; dos puntos abajo
	inc (hl)			;60f8
	call centra_columna_guardia		;60f9
	call quiza_coge_oro_al_andar		;60fc
	ld a,(de)			;60ff   ; DE trae la casilla de debajo, que dejo en la pila 0x5E38
	and a			;6100
	jr z,baja_en_el_aire		;6101
	cp 001h		;6103
	jr z,baja_en_el_aire		;6105
	cp 0ffh		;6107
	jr z,baja_en_el_aire		;6109
	jp figura_de_trepar_g		;610b   ; trepando
baja_en_el_aire:
	ld a,044h		;610e
	ld (0e704h),a		;6110   ; figura del guardia que toca
fin_guardia_baja:
	jp fin_guardia		;6113
hacia_donde:		; A = 0 quieto, 1 izquierda, 2 derecha, 3 sube, 4 baja, 5 sale del hueco
	ld a,d			;6116
	ld (0e707h),a		;6117   ; columna del guardia, para sus cuentas
	ld a,e			;611a
	ld (0e708h),a		;611b   ; fila del guardia, para sus cuentas
	call casilla_del_mapa		;611e
	ld a,(hl)			;6121   ; lo que hay en ella
	cp 0ffh		;6122   ; esta en un hueco?
	jr nz,misma_fila		;6124
	ld a,(0e70fh)		;6126   ; cuanto le queda al guardia metido en el hueco
	cp 001h		;6129   ; y le toca salir
	jp nz,misma_fila		;612b
	xor a			;612e
	ld (0e70fh),a		;612f   ; cuanto le queda al guardia metido en el hueco
	ld a,005h		;6132   ; sale
	ret			;6134
misma_fila:
	ld a,(0e802h)		;6135   ; fila del jugador
	ld b,a			;6138
	ld a,(0e708h)		;6139   ; fila del guardia, para sus cuentas
	cp b			;613c
	jp nz,busca_escalera		;613d   ; en otra fila: hay que buscar escalera
	ld a,(0e707h)		;6140   ; columna del guardia, para sus cuentas
	ld (0e70dh),a		;6143   ; columna que se esta mirando
	ld hl,0e803h		;6146   ; en la misma: a que lado esta el jugador?
	cp (hl)			;6149
	jr nc,camino_a_la_izquierda		;614a
camino_a_la_derecha:		; Mira si puede llegar andando
	ld hl,0e70dh		;614c   ; columna que se esta mirando
	inc (hl)			;614f
	ld a,(0e708h)		;6150   ; fila del guardia, para sus cuentas
	ld e,a			;6153
	ld a,(0e70dh)		;6154   ; columna que se esta mirando
	ld d,a			;6157
	call casilla_del_mapa		;6158   ; casilla a casilla
	ld a,(hl)			;615b   ; lo que hay en ella
	cp 005h		;615c   ; una escalera sostiene
	jr z,derecha_sigue		;615e
	cp 004h		;6160   ; y una cuerda
	jr z,derecha_sigue		;6162
	ld a,(0e708h)		;6164   ; fila del guardia, para sus cuentas
	cp 00fh		;6167   ; la ultima fila, tambien
	jr z,derecha_sigue		;6169
	ld e,a			;616b
	inc e			;616c
	ld a,(0e70dh)		;616d   ; columna que se esta mirando
	ld d,a			;6170
	call casilla_del_mapa		;6171   ; y si no, lo que haya debajo
	ld a,(hl)			;6174   ; lo que hay en ella
	and a			;6175   ; el vacio corta el camino
	jr z,busca_escalera		;6176
	cp 001h		;6178   ; y el ladrillo falso: los guardias saben cual es
	jr z,busca_escalera		;617a
derecha_sigue:
	ld a,(0e803h)		;617c   ; columna del jugador
	ld b,a			;617f
	ld a,(0e70dh)		;6180   ; columna que se esta mirando
	cp b			;6183   ; ha llegado a el
	jr nz,camino_a_la_derecha		;6184
	ld a,002h		;6186   ; a la derecha
	ret			;6188
camino_a_la_izquierda:
	ld hl,0e70dh		;6189   ; columna que se esta mirando
	dec (hl)			;618c
	ld a,(0e708h)		;618d   ; fila del guardia, para sus cuentas
	cp 00fh		;6190   ; la ultima fila sostiene
	jr z,izquierda_sigue		;6192
	ld e,a			;6194
	ld a,(0e70dh)		;6195   ; columna que se esta mirando
	ld d,a			;6198
	call casilla_del_mapa		;6199   ; lo que hay ahi
	ld a,(hl)			;619c   ; lo que hay en ella
	cp 005h		;619d   ; una escalera
	jr z,izquierda_sigue		;619f
	cp 004h		;61a1   ; una cuerda
	jr z,izquierda_sigue		;61a3
	inc e			;61a5
	ld a,(0e70dh)		;61a6   ; columna que se esta mirando
	ld d,a			;61a9
	call casilla_del_mapa		;61aa   ; lo que haya debajo
	ld a,(hl)			;61ad   ; lo que hay en ella
	and a			;61ae   ; el vacio corta el camino
	jr z,busca_escalera		;61af
	cp 001h		;61b1   ; y el ladrillo falso
	jr z,busca_escalera		;61b3
izquierda_sigue:
	ld a,(0e803h)		;61b5   ; columna del jugador
	ld b,a			;61b8
	ld a,(0e70dh)		;61b9   ; columna que se esta mirando
	cp b			;61bc   ; ha llegado a el
	jr nz,camino_a_la_izquierda		;61bd
	ld a,001h		;61bf   ; a la izquierda
	ret			;61c1
busca_escalera:
	xor a			;61c2   ; de momento, quieto
	ld (0e70ah),a		;61c3   ; el camino de esa nota
	ld a,0ffh		;61c6   ; la peor nota posible
	ld (0e709h),a		;61c8   ; la mejor nota encontrada: cuanto menos, mejor
	ld a,(0e707h)		;61cb   ; columna del guardia, para sus cuentas
	ld d,a			;61ce
	ld a,(0e708h)		;61cf   ; fila del guardia, para sus cuentas
	ld e,a			;61d2
	call limites_del_piso		;61d3   ; hasta donde puede andar a cada lado
	call prueba_aqui_mismo		;61d6   ; bajar o subir por donde esta
	call prueba_a_la_izquierda		;61d9   ; lo que haya hacia la izquierda
	call prueba_a_la_derecha		;61dc   ; y hacia la derecha
	ld a,(0e70ah)		;61df   ; lo mejor de todo
	ret			;61e2
limites_del_piso:
	ld a,d			;61e3
	ld (0e70ch),a		;61e4   ; hasta donde puede ir a la izquierda
	ld (0e70bh),a		;61e7   ; hasta donde puede ir a la derecha
	ld c,e			;61ea
limite_izquierdo:
	ld a,(0e70ch)		;61eb   ; hasta donde puede ir a la izquierda
	cp 002h		;61ee   ; el borde del mapa
	jr z,limite_derecho		;61f0
	ld e,c			;61f2
	ld d,a			;61f3
	dec d			;61f4
	call casilla_del_mapa		;61f5   ; lo que hay ahi
	ld a,(hl)			;61f8   ; lo que hay en ella
	cp 002h		;61f9   ; ladrillo
	jr z,limite_derecho		;61fb
	cp 003h		;61fd   ; piedra
	jr z,limite_derecho		;61ff
	cp 005h		;6201   ; una escalera: sigue
	jr z,izquierda_una_mas		;6203
	cp 004h		;6205   ; una cuerda: sigue
	jr z,izquierda_una_mas		;6207
	ld a,c			;6209
	cp 00fh		;620a   ; la ultima fila: sigue
	jr z,izquierda_una_mas		;620c
	ld de,00020h		;620e
	add hl,de			;6211
	ld a,(hl)			;6212   ; lo que hay en ella
	cp 0ffh		;6213   ; un hueco abierto lo cruzan
	jr z,izquierda_una_mas		;6215
	cp 002h		;6217   ; suelo: sigue
	jr z,izquierda_una_mas		;6219
	cp 003h		;621b   ; piedra
	jr z,izquierda_una_mas		;621d
	cp 005h		;621f   ; escalera
	jr nz,ultimo_de_la_izquierda		;6221
izquierda_una_mas:
	ld a,(0e70ch)		;6223   ; hasta donde puede ir a la izquierda
	dec a			;6226
	ld (0e70ch),a		;6227   ; hasta donde puede ir a la izquierda
	cp 002h		;622a
	jp nc,limite_izquierdo		;622c
ultimo_de_la_izquierda:
	ld hl,0e70ch		;622f   ; hasta donde puede ir a la izquierda
	dec (hl)			;6232   ; cuenta la casilla por la que se caeria
limite_derecho:
	ld a,(0e70bh)		;6233   ; hasta donde puede ir a la derecha
	cp 01dh		;6236   ; el borde del mapa
	jr z,fin_limites		;6238
	ld e,c			;623a
	ld a,(0e70bh)		;623b   ; hasta donde puede ir a la derecha
	ld d,a			;623e
	inc d			;623f
	call casilla_del_mapa		;6240   ; lo que hay ahi
	ld a,(hl)			;6243   ; lo que hay en ella
	cp 002h		;6244   ; ladrillo
	jr z,fin_limites		;6246
	cp 003h		;6248   ; piedra
	jr z,fin_limites		;624a
	cp 005h		;624c   ; una escalera: sigue
	jr z,derecha_una_mas		;624e
	cp 004h		;6250   ; una cuerda: sigue
	jr z,derecha_una_mas		;6252
	ld a,c			;6254
	cp 00fh		;6255   ; la ultima fila: sigue
	jr z,derecha_una_mas		;6257
	ld de,00020h		;6259
	add hl,de			;625c
	ld a,(hl)			;625d   ; lo que hay en ella
	cp 0ffh		;625e   ; un hueco abierto lo cruzan
	jr z,derecha_una_mas		;6260
	cp 002h		;6262   ; suelo: sigue
	jr z,derecha_una_mas		;6264
	cp 003h		;6266   ; piedra
	jr z,derecha_una_mas		;6268
	cp 005h		;626a   ; escalera
	jr nz,ultimo_de_la_derecha		;626c
derecha_una_mas:
	ld hl,0e70bh		;626e   ; hasta donde puede ir a la derecha
	inc (hl)			;6271
	jp limite_derecho		;6272
ultimo_de_la_derecha:
	ld hl,0e70bh		;6275   ; hasta donde puede ir a la derecha
	inc (hl)			;6278
fin_limites:
	ret			;6279
nota:		; Lo bueno que es acabar en la fila A y la columna B
	ld c,a			;627a
	ld a,(0e802h)		;627b   ; fila del jugador
	cp c			;627e   ; la misma fila que el jugador
	jr nz,nota_otra_fila		;627f
	ld a,(0e701h)		;6281   ; entonces cuenta la distancia de lado
	cp b			;6284
	jr nc,nota_por_la_izquierda		;6285
	ld e,a			;6287
	ld a,b			;6288
	and a			;6289
	sbc a,e			;628a
	ret			;628b
nota_por_la_izquierda:
	ld a,(0e701h)		;628c   ; columna del guardia que toca
	and a			;628f
	sbc a,b			;6290
	ret			;6291
nota_otra_fila:
	jr nc,nota_por_encima		;6292
	ld d,a			;6294   ; por debajo de el: 200 mas lo que falta
	ld a,c			;6295
	and a			;6296
	sbc a,d			;6297
	add a,0c8h		;6298
	ret			;629a
nota_por_encima:
	and a			;629b
	sbc a,c			;629c
	add a,064h		;629d   ; por encima: 100. Prefieren caer que trepar
	ret			;629f
prueba_a_la_derecha:		; De la punta hacia el
	ld a,(0e70bh)		;62a0   ; hasta donde puede ir a la derecha
	ld hl,0e707h		;62a3   ; columna del guardia, para sus cuentas
	cp (hl)			;62a6   ; ha llegado a donde esta
	ret z			;62a7
	ld a,(0e708h)		;62a8   ; fila del guardia, para sus cuentas
	cp 00fh		;62ab
	jr z,prueba_a_la_derecha_subir		;62ad
	ld e,a			;62af
	inc e			;62b0
	ld a,(0e70bh)		;62b1   ; hasta donde puede ir a la derecha
	ld d,a			;62b4
	call casilla_del_mapa		;62b5   ; lo que hay debajo de esa casilla
	ld a,(hl)			;62b8   ; lo que hay en ella
	cp 0ffh		;62b9   ; hueco, ladrillo o piedra: por ahi no se baja
	jr z,prueba_a_la_derecha_subir		;62bb
	cp 002h		;62bd   ; ladrillo
	jr z,prueba_a_la_derecha_subir		;62bf
	cp 003h		;62c1   ; piedra
	jr z,prueba_a_la_derecha_subir		;62c3
	ld a,(0e70bh)		;62c5   ; hasta donde puede ir a la derecha
	ld d,a			;62c8
	ld a,(0e708h)		;62c9   ; fila del guardia, para sus cuentas
	ld e,a			;62cc
	call hasta_donde_baja		;62cd   ; hasta donde se bajaria
	ld hl,0e70bh		;62d0   ; hasta donde puede ir a la derecha
	ld b,(hl)			;62d3
	call nota		;62d4   ; que nota tiene
	ld hl,0e709h		;62d7   ; la mejor nota encontrada: cuanto menos, mejor
	cp (hl)			;62da   ; mejor que lo que habia?
	jr nc,prueba_a_la_derecha_subir		;62db
	ld (0e709h),a		;62dd   ; la mejor nota encontrada: cuanto menos, mejor
	ld a,002h		;62e0   ; a la derecha
	ld (0e70ah),a		;62e2   ; el camino de esa nota
prueba_a_la_derecha_subir:
	ld a,(0e708h)		;62e5   ; fila del guardia, para sus cuentas
	and a			;62e8
	jr z,derecha_otra_columna		;62e9
	ld e,a			;62eb
	ld a,(0e70bh)		;62ec   ; hasta donde puede ir a la derecha
	ld d,a			;62ef
	call casilla_del_mapa		;62f0
	ld a,(hl)			;62f3   ; lo que hay en ella
	cp 005h		;62f4   ; hay escalera?
	jr nz,derecha_otra_columna		;62f6
	ld a,(0e708h)		;62f8   ; fila del guardia, para sus cuentas
	ld e,a			;62fb
	ld a,(0e70bh)		;62fc   ; hasta donde puede ir a la derecha
	ld d,a			;62ff
	call hasta_donde_sube		;6300   ; hasta donde se subiria
	ld hl,0e70bh		;6303   ; hasta donde puede ir a la derecha
	ld b,(hl)			;6306
	call nota		;6307   ; que nota tiene
	ld hl,0e709h		;630a   ; la mejor nota encontrada: cuanto menos, mejor
	cp (hl)			;630d   ; mejor?
	jr nc,derecha_otra_columna		;630e
	ld (0e709h),a		;6310   ; la mejor nota encontrada: cuanto menos, mejor
	ld a,002h		;6313   ; a la derecha
	ld (0e70ah),a		;6315   ; el camino de esa nota
derecha_otra_columna:
	ld hl,0e70bh		;6318   ; hasta donde puede ir a la derecha
	dec (hl)			;631b
	jp prueba_a_la_derecha		;631c
prueba_a_la_izquierda:		; De la punta hacia el
	ld a,(0e70ch)		;631f   ; hasta donde puede ir a la izquierda
	ld hl,0e707h		;6322   ; columna del guardia, para sus cuentas
	cp (hl)			;6325   ; ha llegado a donde esta
	ret z			;6326
	ld a,(0e708h)		;6327   ; fila del guardia, para sus cuentas
	cp 00fh		;632a
	jr z,prueba_a_la_izquierda_subir		;632c
	ld e,a			;632e
	inc e			;632f
	ld a,(0e70ch)		;6330   ; hasta donde puede ir a la izquierda
	ld d,a			;6333
	call casilla_del_mapa		;6334   ; lo que hay debajo
	ld a,(hl)			;6337   ; lo que hay en ella
	cp 0ffh		;6338   ; hueco, ladrillo o piedra: por ahi no se baja
	jr z,prueba_a_la_izquierda_subir		;633a
	cp 002h		;633c   ; ladrillo
	jr z,prueba_a_la_izquierda_subir		;633e
	cp 003h		;6340   ; piedra
	jr z,prueba_a_la_izquierda_subir		;6342
	ld a,(0e70ch)		;6344   ; hasta donde puede ir a la izquierda
	ld d,a			;6347
	ld a,(0e708h)		;6348   ; fila del guardia, para sus cuentas
	ld e,a			;634b
	call hasta_donde_baja		;634c   ; hasta donde se bajaria
	ld hl,0e70ch		;634f   ; hasta donde puede ir a la izquierda
	ld b,(hl)			;6352
	call nota		;6353   ; que nota tiene
	ld hl,0e709h		;6356   ; la mejor nota encontrada: cuanto menos, mejor
	cp (hl)			;6359   ; mejor?
	jr nc,prueba_a_la_izquierda_subir		;635a
	ld (0e709h),a		;635c   ; la mejor nota encontrada: cuanto menos, mejor
	ld a,001h		;635f   ; a la izquierda
	ld (0e70ah),a		;6361   ; el camino de esa nota
prueba_a_la_izquierda_subir:
	ld a,(0e708h)		;6364   ; fila del guardia, para sus cuentas
	ld e,a			;6367
	and a			;6368
	jr z,izquierda_otra_columna		;6369
	ld a,(0e70ch)		;636b   ; hasta donde puede ir a la izquierda
	ld d,a			;636e
	call casilla_del_mapa		;636f
	ld a,(hl)			;6372   ; lo que hay en ella
	cp 005h		;6373   ; hay escalera?
	jr nz,izquierda_otra_columna		;6375
	ld a,(0e708h)		;6377   ; fila del guardia, para sus cuentas
	ld e,a			;637a
	ld a,(0e70ch)		;637b   ; hasta donde puede ir a la izquierda
	ld d,a			;637e
	call hasta_donde_sube		;637f   ; hasta donde se subiria
	ld hl,0e70ch		;6382   ; hasta donde puede ir a la izquierda
	ld b,(hl)			;6385
	call nota		;6386   ; que nota tiene
	ld hl,0e709h		;6389   ; la mejor nota encontrada: cuanto menos, mejor
	cp (hl)			;638c   ; mejor?
	jr nc,izquierda_otra_columna		;638d
	ld (0e709h),a		;638f   ; la mejor nota encontrada: cuanto menos, mejor
	ld a,001h		;6392   ; a la izquierda
	ld (0e70ah),a		;6394   ; el camino de esa nota
izquierda_otra_columna:
	ld hl,0e70ch		;6397   ; hasta donde puede ir a la izquierda
	inc (hl)			;639a
	jp prueba_a_la_izquierda		;639b
prueba_aqui_mismo:
	ld a,(0e708h)		;639e   ; fila del guardia, para sus cuentas
	cp 00fh		;63a1   ; en la ultima fila no se baja
	jp z,prueba_subir_aqui		;63a3
	ld e,a			;63a6
	inc e			;63a7
	ld a,(0e707h)		;63a8   ; columna del guardia, para sus cuentas
	ld d,a			;63ab
	call casilla_del_mapa		;63ac   ; lo que hay debajo
	ld a,(hl)			;63af   ; lo que hay en ella
	cp 0ffh		;63b0   ; hueco, ladrillo o piedra
	jr z,prueba_subir_aqui		;63b2
	cp 002h		;63b4   ; ladrillo
	jr z,prueba_subir_aqui		;63b6
	cp 003h		;63b8   ; piedra
	jr z,prueba_subir_aqui		;63ba
	ld a,(0e707h)		;63bc   ; columna del guardia, para sus cuentas
	ld d,a			;63bf
	ld a,(0e708h)		;63c0   ; fila del guardia, para sus cuentas
	ld e,a			;63c3
	call hasta_donde_baja		;63c4   ; hasta donde se bajaria
	ld hl,0e707h		;63c7   ; columna del guardia, para sus cuentas
	ld b,(hl)			;63ca
	call nota		;63cb   ; que nota tiene
	ld hl,0e709h		;63ce   ; la mejor nota encontrada: cuanto menos, mejor
	cp (hl)			;63d1   ; mejor?
	jr nc,prueba_subir_aqui		;63d2
	ld (0e709h),a		;63d4   ; la mejor nota encontrada: cuanto menos, mejor
	ld a,004h		;63d7   ; baja
	ld (0e70ah),a		;63d9   ; el camino de esa nota
prueba_subir_aqui:
	ld a,(0e708h)		;63dc   ; fila del guardia, para sus cuentas
	and a			;63df
	ret z			;63e0
	ld e,a			;63e1
	ld a,(0e707h)		;63e2   ; columna del guardia, para sus cuentas
	ld d,a			;63e5
	call casilla_del_mapa		;63e6
	ld a,(hl)			;63e9   ; lo que hay en ella
	cp 005h		;63ea   ; hay escalera?
	ret nz			;63ec
	ld a,(0e707h)		;63ed   ; columna del guardia, para sus cuentas
	ld d,a			;63f0
	ld a,(0e708h)		;63f1   ; fila del guardia, para sus cuentas
	ld e,a			;63f4
	call hasta_donde_sube		;63f5   ; hasta donde se subiria
	ld hl,0e707h		;63f8   ; columna del guardia, para sus cuentas
	ld b,(hl)			;63fb
	call nota		;63fc   ; que nota tiene
	ld hl,0e709h		;63ff   ; la mejor nota encontrada: cuanto menos, mejor
	cp (hl)			;6402   ; mejor?
	ret nc			;6403
	ld (0e709h),a		;6404   ; la mejor nota encontrada: cuanto menos, mejor
	ld a,003h		;6407   ; sube
	ld (0e70ah),a		;6409   ; el camino de esa nota
	ret			;640c
hasta_donde_sube:		; A = la fila en la que se bajaria de la escalera
	ld b,d			;640d
	ld c,e			;640e
sube_una_fila:
	ld d,b			;640f
	ld e,c			;6410
	call casilla_del_mapa		;6411   ; esa casilla
	ld a,(hl)			;6414   ; lo que hay en ella
	cp 005h		;6415   ; se acaba la escalera
	jr nz,fin_sube		;6417
	ld a,d			;6419
	cp 002h		;641a   ; la primera columna
	jr z,sube_mira_derecha		;641c
	dec hl			;641e
	ld a,(hl)			;641f   ; suelo a la izquierda?
	cp 0ffh		;6420   ; hueco abierto
	jr z,sube_puede_bajarse_izq		;6422
	cp 002h		;6424   ; ladrillo
	jr z,sube_puede_bajarse_izq		;6426
	cp 003h		;6428   ; piedra
	jr z,sube_puede_bajarse_izq		;642a
	cp 005h		;642c   ; escalera
	jr z,sube_puede_bajarse_izq		;642e
	ld de,00020h		;6430
	and a			;6433   ; nada
	sbc hl,de		;6434
	ld a,(hl)			;6436   ; lo que hay en ella
	cp 004h		;6437   ; o una cuerda
	jr nz,sube_mira_derecha		;6439
sube_puede_bajarse_izq:
	dec c			;643b
	ld a,(0e802h)		;643c   ; fila del jugador
	cp c			;643f   ; si ya esta a la altura del jugador, aqui se queda
	jr nc,fin_sube		;6440
	inc c			;6442
sube_mira_derecha:
	ld a,c			;6443
	cp 01dh		;6444   ; la ultima columna
	jr z,sube_sigue		;6446
	ld d,b			;6448
	inc d			;6449
	ld e,c			;644a
	call casilla_del_mapa		;644b   ; lo que hay a la derecha
	ld a,(hl)			;644e   ; lo que hay en ella
	cp 0ffh		;644f   ; suelo
	jr z,sube_puede_bajarse_dcha		;6451
	cp 002h		;6453   ; ladrillo
	jr z,sube_puede_bajarse_dcha		;6455
	cp 003h		;6457   ; piedra
	jr z,sube_puede_bajarse_dcha		;6459
	cp 005h		;645b   ; escalera
	jr z,sube_puede_bajarse_dcha		;645d
	ld de,00020h		;645f
	and a			;6462   ; nada
	sbc hl,de		;6463
	ld a,(hl)			;6465   ; lo que hay en ella
	cp 004h		;6466   ; o una cuerda
	jr nz,sube_sigue		;6468
sube_puede_bajarse_dcha:
	dec c			;646a
	ld a,(0e802h)		;646b   ; fila del jugador
	cp c			;646e   ; a la altura del jugador, aqui se queda
	jr nc,fin_sube		;646f
	inc c			;6471
sube_sigue:
	ld a,001h		;6472
	cp c			;6474
	jr nc,fin_sube		;6475
	dec c			;6477
	jp sube_una_fila		;6478
fin_sube:
	ld a,c			;647b
	ret			;647c
hasta_donde_baja:		; A = la fila en la que pararia
	ld b,d			;647d
	ld c,e			;647e
baja_una_fila:
	ld d,b			;647f
	ld e,c			;6480
	inc e			;6481
	call casilla_del_mapa		;6482   ; la de debajo
	ld a,(hl)			;6485   ; lo que hay en ella
	cp 0ffh		;6486   ; un hueco, ladrillo o piedra lo paran
	jr z,fin_baja		;6488
	cp 002h		;648a   ; ladrillo
	jr z,fin_baja		;648c
	cp 003h		;648e   ; piedra
	jr z,fin_baja		;6490
	ld de,00020h		;6492
	and a			;6495   ; nada
	sbc hl,de		;6496
	ld a,(hl)			;6498   ; lo que hay en ella
	and a			;6499   ; si no hay escalera ni cuerda, cae de largo
	jp z,baja_sigue		;649a
	ld a,c			;649d
	cp 002h		;649e   ; la primera columna
	jp z,baja_mira_derecha		;64a0
	dec hl			;64a3
	ld a,(hl)			;64a4   ; lo que hay en ella
	cp 004h		;64a5   ; una cuerda a la izquierda
	jr z,baja_puede_salir_izq		;64a7
	ld de,00020h		;64a9
	add hl,de			;64ac
	ld a,(hl)			;64ad   ; lo que hay en ella
	cp 0ffh		;64ae   ; o suelo por el que salir
	jr z,baja_puede_salir_izq		;64b0
	cp 002h		;64b2   ; ladrillo
	jr z,baja_puede_salir_izq		;64b4
	cp 003h		;64b6   ; piedra
	jr z,baja_puede_salir_izq		;64b8
	cp 005h		;64ba   ; escalera
	jr nz,baja_mira_derecha		;64bc
baja_puede_salir_izq:
	ld a,(0e802h)		;64be   ; fila del jugador
	cp c			;64c1   ; si ha llegado a la altura del jugador, aqui se queda
	jr z,fin_baja		;64c2
	jr c,fin_baja		;64c4
baja_mira_derecha:
	ld a,b			;64c6
	cp 01dh		;64c7   ; la ultima columna
	jp nc,baja_sigue		;64c9
	inc a			;64cc
	ld d,a			;64cd
	ld e,c			;64ce
	call casilla_del_mapa		;64cf   ; la de al lado
	ld a,(hl)			;64d2   ; lo que hay en ella
	cp 004h		;64d3   ; una cuerda a la derecha
	jr z,baja_puede_salir_dcha		;64d5
	ld de,00020h		;64d7
	add hl,de			;64da
	ld a,(hl)			;64db   ; lo que hay en ella
	cp 005h		;64dc   ; o suelo por el que salir
	jr z,baja_puede_salir_dcha		;64de
	cp 0ffh		;64e0   ; hueco abierto
	jr z,baja_puede_salir_dcha		;64e2
	cp 002h		;64e4   ; ladrillo
	jr z,baja_puede_salir_dcha		;64e6
	cp 003h		;64e8   ; piedra
	jr nz,baja_sigue		;64ea
baja_puede_salir_dcha:
	ld a,(0e802h)		;64ec   ; fila del jugador
	cp c			;64ef   ; si ha llegado a la altura del jugador, aqui se queda
	jr z,fin_baja		;64f0
	jr c,fin_baja		;64f2
baja_sigue:
	inc c			;64f4
	ld a,c			;64f5
	cp 010h		;64f6   ; la ultima fila
	jr nc,baja_hasta_el_fondo		;64f8
	jp baja_una_fila		;64fa
baja_hasta_el_fondo:
	ld a,00fh		;64fd
	ret			;64ff
fin_baja:
	ld a,c			;6500
	ret			;6501
mandatos:		; ESC en plena partida: para y ensena los mandatos
	nop			;6502
suelta_esc:
	ld a,007h		;6503
	call 00141h		;6505   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;6508
	jr nz,suelta_esc		;650a
	ld a,(0e8a3h)		;650c   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld (0e8e9h),a		;650f   ; los sonidos, para reanudarlos
	call calla		;6512   ; y se callan
	ld a,(0e8a4h)		;6515   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	or 001h		;6518
	ld (0e8a4h),a		;651a   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	ld hl,06955h		;651d   ; otra rutina de interrupcion mientras tanto
	ld (0fd9bh),hl		;6520
	ld a,(0e8a4h)		;6523   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	res 0,a		;6526
	ld (0e8a4h),a		;6528   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
pinta_mandatos:
	ld a,018h		;652b
	ld (0e875h),a		;652d   ; cuenta de seis cuadros del letrero
	ld a,005h		;6530   ; los hombres, en la columna 5
	ld (0e86ch),a		;6532   ; columna donde se escriben los hombres
	ld a,012h		;6535   ; fila 18
	ld (0e86dh),a		;6537   ; fila donde se escriben los hombres
	ld a,061h		;653a   ; los rotulos: mandatos, hombres y cursor
	ld (0e8a2h),a		;653c   ; que rotulos tiene que pintar la interrupcion
	ld a,040h		;653f
	ld (0e9f2h),a		;6541   ; que mas tiene que pintar la interrupcion
	call vdp_con_avisos		;6544   ; y todo eso lo pinta la interrupcion
	ei			;6547
	ld hl,(0e868h)		;6548   ; hombres que quedan
	ld de,0e892h		;654b   ; los hombres en letras
	call numero_a_letras		;654e   ; a letras
espera_mandato:
	call lee_una_fila		;6551   ; una fila del teclado
	ld hl,06a27h		;6554   ; la tabla de ocho teclas
	ld de,espera_mandato		;6557
	ld a,008h		;655a
	jp busca_tecla		;655c   ; y a la rutina de la que sea
pantalla_de_niveles:		; C: para elegir nivel, mirarlos o editar
	call vdp_sin_avisos		;655f
	ld a,040h		;6562
	ld (0e9f2h),a		;6564   ; que mas tiene que pintar la interrupcion
	call espera_que_suelten		;6567
	ld a,012h		;656a   ; los rotulos de esta pantalla
	ld (0e8a2h),a		;656c   ; que rotulos tiene que pintar la interrupcion
	ld a,01bh		;656f   ; el nivel, en la columna 27
	ld (0e86ah),a		;6571   ; columna donde se escribe el nivel
	ld a,010h		;6574
	ld (0e86bh),a		;6576   ; fila donde se escribe el nivel
	ld a,008h		;6579
	ld (0e9f4h),a		;657b   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call carga_y_pinta		;657e   ; el mapa de ese nivel
pinta_el_nivel:
	ld hl,(0e866h)		;6581   ; nivel
	ld de,0e88ch		;6584   ; el nivel en letras
	call numero_a_letras		;6587   ; a letras
espera_mandato_nivel:
	call lee_una_fila		;658a
	ld hl,06a47h		;658d   ; la tabla de siete
	ld de,espera_mandato_nivel		;6590
	ld a,007h		;6593
	jp busca_tecla		;6595
elige_nivel:		; R: pide un numero de nivel
	call vdp_con_avisos		;6598
	ld a,040h		;659b
	ld (0e9f2h),a		;659d   ; que mas tiene que pintar la interrupcion
	call tres_filas_en_blanco		;65a0   ; tres filas en blanco
	ld a,094h		;65a3   ; PLAY LEVEL?
	ld (0e8a2h),a		;65a5   ; que rotulos tiene que pintar la interrupcion
	ld a,000h		;65a8
	ld (0e9f1h),a		;65aa   ; lo que hay debajo del cursor
	ld a,017h		;65ad   ; donde se teclea
	ld (0e86ah),a		;65af   ; columna donde se escribe el nivel
	ld (0e944h),a		;65b2   ; columna del cursor
	ld a,011h		;65b5
	ld (0e86bh),a		;65b7   ; fila donde se escribe el nivel
	ld (0e945h),a		;65ba   ; fila del cursor
	ld e,011h		;65bd
	call pide_nivel		;65bf   ; lee el numero
	ld a,(0e866h)		;65c2   ; nivel
	ld ix,0e946h		;65c5   ; ultimo nivel que cabe: 55 u 85
	ld b,(ix+000h)		;65c9
	inc b			;65cc
	cp b			;65cd   ; pasado el ultimo: otra vez
	jp nc,elige_nivel		;65ce
	call quita_sprites		;65d1
	jp pantalla_de_niveles		;65d4
editor:		; E: el editor de niveles
	call vdp_sin_avisos		;65d7
	call quita_sprites		;65da
	ld a,011h		;65dd
	ld (0e9f2h),a		;65df   ; que mas tiene que pintar la interrupcion
editor_cursor:
	ld a,002h		;65e2   ; el cursor, arriba a la izquierda
	ld (0e944h),a		;65e4   ; columna del cursor
	ld a,000h		;65e7
	ld (0e945h),a		;65e9   ; fila del cursor
	call de_fabrica		;65ec   ; un nivel de fabrica no se puede cambiar
	ld b,042h		;65ef
	cp b			;65f1
	jp nz,editor_viene_de_cinta		;65f2
	ld a,(0e866h)		;65f5   ; nivel
	cp 033h		;65f8   ; del 51 en adelante si
	jp c,editor_en_blanco		;65fa
editor_viene_de_cinta:
	ld a,(0e9f2h)		;65fd   ; que mas tiene que pintar la interrupcion
	bit 2,a		;6600
	jp nz,editor_pinta		;6602
	ld a,(0e9f2h)		;6605   ; que mas tiene que pintar la interrupcion
	bit 1,a		;6608
	jp nz,editor_pinta		;660a
editor_en_blanco:
	call borra_mapa		;660d   ; para uno de fabrica empieza con el mapa vacio
	call pinta_mapa		;6610
editor_pinta:
	ld a,000h		;6613
	ld (0e9f4h),a		;6615   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	ld a,011h		;6618
	ld (0e9f2h),a		;661a   ; que mas tiene que pintar la interrupcion
	ld a,010h		;661d
	ld (0e8a2h),a		;661f   ; que rotulos tiene que pintar la interrupcion
	ld a,017h		;6622
	ld (0e86ah),a		;6624   ; columna donde se escribe el nivel
	ld a,012h		;6627
	ld (0e86bh),a		;6629   ; fila donde se escribe el nivel
	ld hl,(0e866h)		;662c   ; nivel
	ld de,0e88ch		;662f   ; el numero de nivel
	call numero_a_letras		;6632   ; a letras
	ld hl,0e402h		;6635   ; la primera casilla que se puede tocar
	ld a,(hl)			;6638   ; lo que hay en ella
	ld (0e9f1h),a		;6639   ; lo que hay debajo del cursor
	xor a			;663c
	ld (0e945h),a		;663d   ; fila del cursor
	ld (0e9f3h),a		;6640   ; para que la tecla no se repita en el acto
	ld a,002h		;6643
	ld (0e944h),a		;6645   ; columna del cursor
	call nada_3		;6648   ; anulada: vuelve sin hacer nada
	call pinta_mapa		;664b   ; el mapa entero
	call vdp_con_avisos		;664e
editor_tecla:
	call quita_sprites		;6651
	call repite_la_tecla		;6654   ; que no repita demasiado deprisa
	call lee_editor		;6657   ; una tecla del editor
	push af			;665a
	ld a,(0e944h)		;665b   ; columna del cursor
	ld d,a			;665e
	ld a,(0e945h)		;665f   ; fila del cursor
	ld e,a			;6662
	call casilla_del_mapa		;6663   ; la casilla del cursor
	pop af			;6666
	ld c,01ch		;6667   ; 0x1C: cursor a la derecha
	cp c			;6669
	jp z,editor_derecha		;666a
	ld c,01dh		;666d   ; 0x1D: a la izquierda
	cp c			;666f
	jp z,editor_izquierda		;6670
	ld c,01eh		;6673   ; 0x1E: arriba
	cp c			;6675
	jp z,editor_arriba		;6676
	ld c,01fh		;6679   ; 0x1F: abajo
	cp c			;667b
	jp z,editor_abajo		;667c
	ld b,00ah		;667f   ; del 0 al 9: poner esa pieza
	ld c,030h		;6681
editor_cifra:
	cp c			;6683
	jp z,editor_pone_pieza		;6684
	inc c			;6687
	djnz editor_cifra		;6688
	ld c,04dh		;668a   ; M: guardar en memoria
	cp c			;668c
	jp z,editor_memoria		;668d
	ld c,054h		;6690   ; T: guardar en cinta
	cp c			;6692
	jp z,editor_cinta		;6693
	ld c,053h		;6696   ; S: guardar
	cp c			;6698
	jp z,editor_guardar		;6699
	ld c,04ch		;669c   ; L: cargar
	cp c			;669e
	jp z,editor_cargar		;669f
	ld c,043h		;66a2   ; C: borrar
	cp c			;66a4
	jp z,editor_borra		;66a5
	ld c,052h		;66a8   ; R: salir
	cp c			;66aa
	jp z,editor_sale		;66ab
	jp editor_tecla		;66ae
editor_memoria:
	ld a,0ffh		;66b1
editor_guarda_modo:
	ld (0e947h),a		;66b3   ; 0 cinta, 0xFF memoria
	ld hl,0e9f2h		;66b6   ; que mas tiene que pintar la interrupcion
	set 0,(hl)		;66b9   ; hay que repintar los rotulos
	jp editor_tecla		;66bb
editor_cinta:
	ld a,000h		;66be
	jr editor_guarda_modo		;66c0
editor_sale:
	ld a,00eh		;66c2
	ld (0e877h),a		;66c4   ; el cursor, a punto de apagarse
	halt			;66c7
	jp pantalla_de_niveles		;66c8
editor_derecha:
	ld a,(0e944h)		;66cb   ; columna del cursor
	ld c,01dh		;66ce   ; la columna 29 es la ultima
	cp c			;66d0
	jp nc,fin_editor_derecha		;66d1
	push af			;66d4
	ld a,00fh		;66d5   ; para que quede la pieza y no el cursor
	ld (0e877h),a		;66d7   ; parpadeo del cursor
	halt			;66da
	pop af			;66db
	inc a			;66dc
	ld (0e944h),a		;66dd   ; columna del cursor
	inc hl			;66e0
	ld a,(hl)			;66e1
	ld (0e9f1h),a		;66e2   ; lo que hay debajo del cursor
fin_editor_derecha:
	jp editor_tecla		;66e5
editor_izquierda:
	ld a,(0e944h)		;66e8   ; columna del cursor
	ld c,003h		;66eb   ; la 2 es la primera
	cp c			;66ed
	jp c,fin_editor_izquierda		;66ee
	push af			;66f1
	ld a,00fh		;66f2   ; para que quede la pieza y no el cursor
	ld (0e877h),a		;66f4   ; parpadeo del cursor
	halt			;66f7
	pop af			;66f8
	dec a			;66f9
	ld (0e944h),a		;66fa   ; columna del cursor
	dec hl			;66fd
	ld a,(hl)			;66fe
	ld (0e9f1h),a		;66ff   ; lo que hay debajo del cursor
fin_editor_izquierda:
	jp editor_tecla		;6702
editor_arriba:
	ld a,(0e945h)		;6705   ; fila del cursor
	ld c,000h		;6708
	cp c			;670a
	jp z,fin_editor_arriba		;670b
	push af			;670e
	ld a,00fh		;670f   ; para que quede la pieza y no el cursor
	ld (0e877h),a		;6711   ; parpadeo del cursor
	halt			;6714
	pop af			;6715
	dec a			;6716
	ld (0e945h),a		;6717   ; fila del cursor
	ld bc,00020h		;671a   ; una fila menos
	and a			;671d
	sbc hl,bc		;671e
	ld a,(hl)			;6720
	ld (0e9f1h),a		;6721   ; lo que hay debajo del cursor
fin_editor_arriba:
	jp editor_tecla		;6724
editor_abajo:
	ld a,(0e945h)		;6727   ; fila del cursor
	ld c,00fh		;672a   ; la fila 15 es la ultima
	cp c			;672c
	jp z,fin_editor_abajo		;672d
	push af			;6730
	ld a,00fh		;6731   ; para que quede la pieza y no el cursor
	ld (0e877h),a		;6733   ; parpadeo del cursor
	halt			;6736
	pop af			;6737
	inc a			;6738
	ld (0e945h),a		;6739   ; fila del cursor
	ld bc,00020h		;673c   ; una fila mas
	add hl,bc			;673f
	ld a,(hl)			;6740
	ld (0e9f1h),a		;6741   ; lo que hay debajo del cursor
fin_editor_abajo:
	jp editor_tecla		;6744
editor_pone_pieza:
	ld d,039h		;6747   ; el 9 es el jugador
	cp d			;6749
	jp z,editor_un_jugador		;674a
	ld d,038h		;674d   ; y el 8, un guardia
	cp d			;674f
	jp z,editor_cinco_guardias		;6750
	jp editor_pon		;6753
editor_un_jugador:
	push af			;6756
	push hl			;6757
	ld d,009h		;6758
	call cuenta_piezas		;675a   ; solo puede haber uno
	xor a			;675d
	cp e			;675e
	jp nz,editor_no_cabe		;675f
	pop hl			;6762
	pop af			;6763
	jp editor_pon		;6764
editor_cinco_guardias:
	push af			;6767
	push hl			;6768
	ld d,008h		;6769
	call cuenta_piezas		;676b   ; cuantos hay ya
	ld a,004h		;676e   ; cinco como mucho
	cp e			;6770
	jp c,editor_no_cabe		;6771
	pop hl			;6774
	pop af			;6775
editor_pon:
	ld b,030h		;6776
	sub b			;6778   ; de letra a numero
	ld (0e9f1h),a		;6779   ; lo que hay debajo del cursor
	ld (hl),a			;677c
	call espera_que_suelten		;677d   ; hasta que se suelte
	jp editor_tecla		;6780
editor_no_cabe:
	pop hl			;6783
	pop af			;6784
	jp editor_tecla		;6785
editor_guardar:		; S
	ld a,002h		;6788
	ld (0e9f4h),a		;678a   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	ld a,012h		;678d
	ld (0e9f2h),a		;678f   ; que mas tiene que pintar la interrupcion
	call quita_el_cursor		;6792   ; quita el cursor
	ld a,000h		;6795
	ld (0e9f1h),a		;6797   ; lo que hay debajo del cursor
	ld a,017h		;679a   ; la columna donde se teclea
	ld (0e944h),a		;679c   ; columna del cursor
	ld a,012h		;679f
	ld (0e945h),a		;67a1   ; fila del cursor
	ld e,012h		;67a4
	call pide_nivel		;67a6   ; en que nivel
	call vdp_sin_avisos		;67a9
	call de_fabrica		;67ac   ; los de fabrica, no
	ld b,042h		;67af
	cp b			;67b1
	jp nz,guarda_de_verdad		;67b2
	ld a,(0e866h)		;67b5   ; nivel
	cp 033h		;67b8   ; aviso: es un nivel de los buenos
	jp c,aviso_de_fabrica		;67ba
guarda_de_verdad:
	call vdp_sin_avisos		;67bd
	call empaqueta		;67c0   ; a la memoria
	call graba_en_cinta		;67c3   ; y a la cinta, si toca
	jp editor_cursor		;67c6
graba_en_cinta:
	ld a,(0e947h)		;67c9   ; 0 cinta, 0xFF memoria
	or a			;67cc
	ret nz			;67cd   ; en modo memoria, nada
	ld hl,0685bh		;67ce   ; la marca: LR][
	ld de,0e938h		;67d1   ; cabecera de cinta: cuatro letras de marca y el nivel
	ld bc,00004h		;67d4
	ldir		;67d7
	ld a,(0e866h)		;67d9   ; nivel
	cp 033h		;67dc
	ret c			;67de
	ld ix,0e946h		;67df   ; el ultimo que cabe
	ld b,(ix+000h)		;67e3
	inc b			;67e6
	cp b			;67e7
	ret nc			;67e8
	ld (0e93ch),a		;67e9   ; y el numero de nivel
	ld a,001h		;67ec   ; cabecera larga
	ld hl,0e938h		;67ee   ; cabecera de cinta: cuatro letras de marca y el nivel
	ld bc,00005h		;67f1   ; cinco bytes
	call graba_cinta		;67f4
	or a			;67f7
	jp z,error_de_cinta		;67f8
	call donde_esta_el_nivel		;67fb   ; el mapa
	xor a			;67fe   ; cabecera corta
	ld bc,00100h		;67ff   ; 256 bytes
	call graba_cinta		;6802
	or a			;6805
	jp z,error_de_cinta		;6806
	ret			;6809
error_de_cinta:		; No dice nada: solo vuelve
	ret			;680a
editor_cargar:		; L
	ld a,002h		;680b
	ld (0e9f4h),a		;680d   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	ld a,014h		;6810
	ld (0e9f2h),a		;6812   ; que mas tiene que pintar la interrupcion
	call quita_el_cursor		;6815   ; quita el cursor
	ld a,000h		;6818
	ld (0e9f1h),a		;681a   ; lo que hay debajo del cursor
	ld a,017h		;681d   ; la columna donde se teclea
	ld (0e944h),a		;681f   ; columna del cursor
	ld a,012h		;6822
	ld (0e945h),a		;6824   ; fila del cursor
	ld e,012h		;6827
	call pide_nivel		;6829   ; que nivel
	call vdp_sin_avisos		;682c
	call de_fabrica		;682f   ; los de fabrica, no
	ld b,042h		;6832
	cp b			;6834
	jp nz,carga_de_verdad		;6835
	ld a,(0e866h)		;6838   ; nivel
	cp 033h		;683b
	jp c,aviso_de_fabrica		;683d
carga_de_verdad:
	call borra_los_huecos		;6840
	call lee_de_cinta		;6843   ; de la cinta a la memoria
	call desempaqueta		;6846   ; y de la memoria al mapa
	call prepara_mapa		;6849
	call borra_si_no_vale		;684c
	jp editor_cursor		;684f
editor_borra:		; C
	call borra_mapa		;6852
	call pinta_mapa		;6855
	jp editor_tecla		;6858

; ----------------------------------------------------------------------
; DATOS marca_de_cinta: LR][: las letras por las que empieza cada nivel
;   grabado
;   0x685b..0x685f  (4 bytes)
DATA_marca_de_cinta:
	defb 04ch,052h,05dh,05bh	; 685b

; ----------------------------------------------------------------------
; DATOS moo_niitani: MOO.NIITANI.COPMPILE, tal cual, con la errata. Va detras
;   de la marca, pero solo se copian cuatro letras: no lo lee nadie
;   0x685f..0x6873  (20 bytes)
DATA_moo_niitani:
	defb 04dh,04fh,04fh,02eh,04eh,049h,049h,054h,041h,04eh,049h,02eh,043h,04fh,050h,04dh	; 685f  MOO.NIITANI.COPM
	defb 050h,049h,04ch,045h	; 686f

; ----------------------------------------------------------------------
; DATOS cinco_ceros
;   0x6873..0x6878  (5 bytes)
DATA_cinco_ceros:
	defb 000h,000h,000h,000h,000h	; 6873

; ======================================================================
; CODIGO 0x6878..0x690c  (148 bytes)
; ======================================================================


lee_de_cinta:
	ld a,(0e947h)		;6878   ; 0 cinta, 0xFF memoria
	or a			;687b
	ret nz			;687c   ; en modo memoria, nada
	ld hl,06873h		;687d   ; cinco ceros
	ld de,0e938h		;6880   ; cabecera de cinta: cuatro letras de marca y el nivel
	ld bc,00005h		;6883
	ldir		;6886
	ld a,(0e866h)		;6888   ; nivel
	cp 033h		;688b
	ret c			;688d
	ld ix,0e946h		;688e   ; el ultimo que cabe
	ld b,(ix+000h)		;6892
	inc b			;6895
	cp b			;6896
	ret nc			;6897
busca_cabecera:
	ld hl,0e938h		;6898   ; cinco bytes
	ld bc,00005h		;689b
	call lee_cinta		;689e
	or a			;68a1
	jp z,error_de_cinta		;68a2
	ld hl,0e938h		;68a5   ; cabecera de cinta: cuatro letras de marca y el nivel
	ld de,0685bh		;68a8   ; tienen que empezar por LR][
	ld b,004h		;68ab
compara_marca:
	ld a,(de)			;68ad
	cp (hl)			;68ae
	jp nz,error_de_cinta		;68af
	inc hl			;68b2
	inc de			;68b3
	djnz compara_marca		;68b4
	ld a,(0e93ch)		;68b6   ; nivel que dice la cinta
	cp 033h		;68b9   ; de los de fabrica no se admite
	ret c			;68bb
	ld ix,0e946h		;68bc   ; ultimo nivel que cabe: 55 u 85
	ld b,(ix+000h)		;68c0
	inc b			;68c3
	cp b			;68c4
	ret nc			;68c5
	ld b,a			;68c6
	ld a,(0e866h)		;68c7   ; nivel
	cp b			;68ca   ; es el que se pidio?
	jp nz,se_salta_uno		;68cb
	call donde_esta_el_nivel		;68ce   ; al sitio de ese nivel
	ld bc,00100h		;68d1   ; 256 bytes
	call lee_cinta		;68d4
	or a			;68d7
	jp z,error_de_cinta		;68d8
	ret			;68db
se_salta_uno:
	ld d,01bh		;68dc   ; SKIP: es otro
	ld e,012h		;68de
	ld hl,0690ch		;68e0
	call escribe_texto		;68e3   ; lo dice en la pantalla
	ld e,002h		;68e6
	call pausa_larga		;68e8   ; un momento
	ld d,01bh		;68eb
	ld e,012h		;68ed
	ld b,004h		;68ef
borra_skip:
	push bc			;68f1
	push de			;68f2
	xor a			;68f3
	call pinta		;68f4
	pop de			;68f7
	pop bc			;68f8
	inc d			;68f9
	djnz borra_skip		;68fa
	call donde_esta_el_nivel		;68fc   ; lo lee igualmente
	ld bc,00100h		;68ff
	call lee_cinta		;6902
	or a			;6905
	jp z,error_de_cinta		;6906
	jp lee_de_cinta		;6909   ; y a por el siguiente

; ----------------------------------------------------------------------
; DATOS texto_skip: SKIP
;   0x690c..0x6911  (5 bytes)
DATA_texto_skip:
	defb 053h,04bh,049h,050h,0ffh	; 690c

; ======================================================================
; CODIGO 0x6911..0x6a27  (278 bytes)
; ======================================================================


espera_que_suelten:
	ld b,009h		;6911
mira_que_suelten:
	ld a,b			;6913
	call 00141h		;6914   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;6917   ; alguna apretada
	jr nz,espera_que_suelten		;6919
	dec b			;691b
	jp p,mira_que_suelten		;691c
	ret			;691f
lee_una_fila:		; B = numero de fila, C = sus teclas; cada vez, una distinta
	jr fila_siguiente		;6920
vuelve_a_la_novena:
	ld a,009h		;6922
	ld (0e876h),a		;6924   ; fila del teclado que toca leer
fila_siguiente:
	ld a,(0e876h)		;6927   ; fila del teclado que toca leer
	sub 001h		;692a
	jr c,vuelve_a_la_novena		;692c
	ld (0e876h),a		;692e   ; fila del teclado que toca leer
	ld b,a			;6931
	call 00141h		;6932   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld c,a			;6935
	ret			;6936
deja_los_mandatos:
	call vdp_sin_avisos		;6937
	call quita_sprites		;693a
	ld a,(0e8a4h)		;693d   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	and 0feh		;6940
	ld (0e8a4h),a		;6942   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	call pinta_parte_de_abajo		;6945   ; el marcador, otra vez
	call pinta_hombres_y_nivel		;6948
	ld hl,04338h		;694b   ; y la interrupcion de jugar
	ld (0fd9bh),hl		;694e
	call vdp_con_avisos		;6951
	ret			;6954
interrupcion_mandatos:		; La de los mandatos y el editor
	pop af			;6955   ; tira la vuelta a la BIOS
	call 0013eh		;6956   ; BIOS RDVDP - Reads VDP status register
	call vdp_sin_avisos		;6959
	call pinta_rotulos		;695c   ; los rotulos de abajo
	call pinta_editor		;695f   ; y el cursor y lo que se edita
	call parpadeo		;6962   ; el parpadeo
	call sonido		;6965   ; el sonido
	call cuenta_de_tres		;6968
	call vdp_con_avisos		;696b
	pop ix		;696e   ; los registros que apilo la BIOS
	pop iy		;6970
	pop af			;6972
	pop bc			;6973
	pop de			;6974
	pop hl			;6975
	ex af,af'			;6976
	exx			;6977
	pop af			;6978
	pop bc			;6979
	pop de			;697a
	pop hl			;697b
	ei			;697c
	ret			;697d
pinta_rotulos:		; Un bit de 0xE8A2 por cada cosa
	ld a,(0e8a2h)		;697e   ; que rotulos tiene que pintar la interrupcion
	rra			;6981
	jp c,rotulo_mandatos		;6982   ; los mandatos
	rra			;6985
	jp c,rotulo_niveles		;6986   ; la pantalla de niveles
	rra			;6989
	jp c,rotulo_pedir_nivel		;698a   ; pedir nivel
	rra			;698d
	call c,rotulo_marcador		;698e   ; el marcador
	rra			;6991
	call c,rotulo_nivel		;6992   ; el nivel
	rra			;6995
	call c,rotulo_hombres		;6996   ; los hombres
	rra			;6999
	call c,signo_que_parpadea		;699a   ; el signo que parpadea
	rra			;699d
	call c,cursor		;699e   ; y el cursor
fin_rotulos:
	ret			;69a1
pinta_editor:		; Un bit de 0xE9F2 por cada cosa
	ld a,(0e9f2h)		;69a2   ; que mas tiene que pintar la interrupcion
	rra			;69a5
	jp c,rotulo_editor		;69a6   ; los rotulos del editor
	rra			;69a9
	call c,pregunta_guardar		;69aa   ; SAVE LEVEL?
	rra			;69ad
	call c,pregunta_cargar		;69ae   ; LOAD LEVEL?
	rra			;69b1
	call c,tres_filas_en_blanco		;69b2   ; borrar los rotulos
	rra			;69b5
	call c,cursor		;69b6   ; el cursor
	rra			;69b9
	call c,borra_pregunta		;69ba   ; borrar la pregunta
	rra			;69bd
	call c,copia_sprites		;69be   ; los sprites
	ret			;69c1
parpadeo:
	ld a,(0e877h)		;69c2   ; parpadeo del cursor
	inc a			;69c5
	cp 020h		;69c6   ; 32 cuadros
	jr c,guarda_parpadeo		;69c8
	xor a			;69ca
guarda_parpadeo:
	ld (0e877h),a		;69cb   ; parpadeo del cursor
	ret			;69ce
sonido:
	ld a,(0e86fh)		;69cf   ; sin sonido si no es cero
	rra			;69d2   ; sonido quitado
	jr c,calla_y_repone		;69d3
	ld a,(0e8a3h)		;69d5   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	call nz,pon_envolvente		;69d8   ; la envolvente, para todos
	rra			;69db
	jp c,son_morir		;69dc   ; morir
	rra			;69df
	jp c,son_oro		;69e0   ; oro
	rra			;69e3
	jp c,son_cavar		;69e4   ; cavar
	rra			;69e7
	jp c,son_nivel_hecho		;69e8   ; nivel hecho
	rra			;69eb
	jp c,son_caer		;69ec   ; caer
	rra			;69ef
	jp c,son_atrapado		;69f0   ; guardia atrapado
calla_y_repone:
	call calla		;69f3
	call repone_tonos		;69f6
	xor a			;69f9
	ld (0e8a3h),a		;69fa   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
fin_sonido:
	ret			;69fd
repone_tonos:		; Todos los sonidos, a su tono de salida
	ld a,03ch		;69fe
	ld (0e87bh),a		;6a00   ; tono del sonido de cavar
	ld (0e87dh),a		;6a03   ; tono del sonido de caer
	ld a,0ffh		;6a06
	ld (0e87ch),a		;6a08   ; tono del sonido de nivel hecho
	ld (0e87eh),a		;6a0b   ; tono del sonido de guardia atrapado
	ld a,0a0h		;6a0e
	ld (0e879h),a		;6a10   ; tono del sonido de morir
	ld a,032h		;6a13
	ld (0e87ah),a		;6a15   ; tono del sonido del oro
	ret			;6a18
cuenta_de_tres:
	ld a,(0e878h)		;6a19   ; cuenta de tres cuadros del sonido
	inc a			;6a1c
	cp 003h		;6a1d
	jp c,guarda_cuenta_de_tres		;6a1f
	xor a			;6a22
guarda_cuenta_de_tres:
	ld (0e878h),a		;6a23   ; cuenta de tres cuadros del sonido
	ret			;6a26

; ----------------------------------------------------------------------
; DATOS teclas_de_mandatos: Ocho entradas: teclas, fila y rutina. A, L, H, I,
;   N, ESC, S y C
;   0x6a27..0x6a47  (32 bytes)
DATA_teclas_de_mandatos:
	defb 0bfh,002h,063h,06ah,0fdh,004h,06ch,06ah,0dfh,003h,082h,06ah,0bfh,003h,098h,06ah	; 6a27  ..cj..lj...j...j
	defb 0f7h,004h,0ach,06ah,0fbh,007h,0d8h,06ah,0feh,005h,0ech,06ah,0feh,003h,069h,06ah	; 6a37  ...j...j...j..ij

; ----------------------------------------------------------------------
; DATOS teclas_de_niveles: Siete: P, R, cursor derecha, cursor izquierda, ESC
;   con STOP y RETURN, E y F
;   0x6a47..0x6a63  (28 bytes)
DATA_teclas_de_niveles:
	defb 0dfh,004h,005h,06bh,07fh,004h,01bh,06bh,07fh,008h,01eh,06bh,0efh,008h,049h,06bh	; 6a47  ...k...k...k..Ik
	defb 06bh,007h,07ah,06bh,0fbh,003h,06fh,06bh,0f7h,003h,072h,06bh	; 6a57  k.zk..ok..rk

; ======================================================================
; CODIGO 0x6a63..0x707f  (1564 bytes)
; ======================================================================


mandato_abandonar:		; A
	call deja_los_mandatos		;6a63
	jp pillado		;6a66   ; como si lo hubieran pillado
mandato_niveles:		; C
	jp pantalla_de_niveles		;6a69
mandato_lento:		; L
	ld a,(0e861h)		;6a6c   ; cuadros por paso: cuanto menos, mas rapido
	inc a			;6a6f
	ld b,007h		;6a70   ; siete cuadros por paso es lo mas lento
	cp b			;6a72
	jr c,guarda_lento		;6a73
	ld a,006h		;6a75
guarda_lento:
	ld (0e861h),a		;6a77   ; cuadros por paso: cuanto menos, mas rapido
	ld b,032h		;6a7a   ; un pitido
	call pitido		;6a7c
	jp pinta_mandatos		;6a7f
mandato_rapido:		; H
	ld a,(0e861h)		;6a82   ; cuadros por paso: cuanto menos, mas rapido
	dec a			;6a85
	ld b,002h		;6a86   ; tres, lo mas rapido
	cp b			;6a88
	jr nc,guarda_rapido		;6a89
	ld a,002h		;6a8b
guarda_rapido:
	ld (0e861h),a		;6a8d   ; cuadros por paso: cuanto menos, mas rapido
	ld b,032h		;6a90   ; un pitido
	call pitido		;6a92
	jp pinta_mandatos		;6a95
mandato_un_hombre:		; I: un hombre mas, y sin pagar nada
	ld a,(0e868h)		;6a98   ; hombres que quedan
	inc a			;6a9b
	cp 064h		;6a9c   ; hasta 99
	jp nc,pinta_mandatos		;6a9e
	ld (0e868h),a		;6aa1   ; hombres que quedan
	ld b,007h		;6aa4   ; un pitido corto
	call pitido		;6aa6
	jp pinta_mandatos		;6aa9
mandato_nivel_siguiente:		; N: al nivel siguiente
	ld a,008h		;6aac
	ld (0e9f4h),a		;6aae   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	ld a,(0e866h)		;6ab1   ; nivel
	ld ix,0e946h		;6ab4   ; el ultimo que cabe
	cp (ix+000h)		;6ab8   ; el ultimo que cabe
	jr c,pasa_de_nivel		;6abb
	jp pinta_mandatos		;6abd
pasa_de_nivel:
	inc a			;6ac0
	ld (0e866h),a		;6ac1   ; nivel
	ld a,001h		;6ac4   ; con el sonido de morir
	ld (0e8a3h),a		;6ac6   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
espera_ese_sonido:
	ld a,(0e8a3h)		;6ac9   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	and a			;6acc
	jr nz,espera_ese_sonido		;6acd
	call cambia_de_nivel		;6acf   ; cierra, carga y abre
	call deja_los_mandatos		;6ad2
	jp vuelve_a_jugar		;6ad5
mandato_seguir:		; ESC
	ld b,032h		;6ad8
	call pitido		;6ada
	ld a,(0e8e9h)		;6add   ; los sonidos que habia
	ld (0e8a3h),a		;6ae0   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	call deja_los_mandatos		;6ae3
	call espera_que_suelten		;6ae6
	jp sigue_la_partida		;6ae9
mandato_sonido:		; S
	ld b,032h		;6aec
	call pitido		;6aee
	ld a,(0e86fh)		;6af1   ; sin sonido si no es cero
	xor 0ffh		;6af4   ; lo que era, al reves
	ld (0e86fh),a		;6af6   ; sin sonido si no es cero
suelta_la_s:
	ld a,005h		;6af9
	call 00141h		;6afb   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;6afe
	jr nz,suelta_la_s		;6b00
	jp pinta_mandatos		;6b02
niveles_jugar:		; P: a jugar en el nivel que se ve
	ld b,050h		;6b05
	call pitido		;6b07
	call calla		;6b0a
	ld a,000h		;6b0d
	ld (0e9f4h),a		;6b0f   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call carga_y_pinta		;6b12
	call deja_los_mandatos		;6b15
	jp vuelve_a_jugar		;6b18
niveles_elegir:		; R
	jp elige_nivel		;6b1b
niveles_siguiente:		; El cursor a la derecha
	ld a,040h		;6b1e
	ld (0e9f2h),a		;6b20   ; que mas tiene que pintar la interrupcion
	ld a,(0e866h)		;6b23   ; nivel
	ld ix,0e946h		;6b26   ; el ultimo que cabe
	cp (ix+000h)		;6b2a   ; el ultimo que cabe
	jr c,niveles_uno_mas		;6b2d
	jp pinta_mandatos		;6b2f
niveles_uno_mas:
	inc a			;6b32
	ld (0e866h),a		;6b33   ; nivel
	ld a,008h		;6b36
	ld (0e9f4h),a		;6b38   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call carga_y_pinta		;6b3b
	ld b,01eh		;6b3e
	call pitido		;6b40
	call calla		;6b43
	jp pinta_el_nivel		;6b46
niveles_anterior:		; El cursor a la izquierda
	ld a,040h		;6b49
	ld (0e9f2h),a		;6b4b   ; que mas tiene que pintar la interrupcion
	ld a,(0e866h)		;6b4e   ; nivel
	cp 002h		;6b51   ; del primero no baja
	jr nc,niveles_uno_menos		;6b53
	jp pinta_mandatos		;6b55
niveles_uno_menos:
	dec a			;6b58
	ld (0e866h),a		;6b59   ; nivel
	ld a,008h		;6b5c
	ld (0e9f4h),a		;6b5e   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call carga_y_pinta		;6b61
	ld b,01eh		;6b64
	call pitido		;6b66
	call calla		;6b69
	jp pinta_el_nivel		;6b6c
niveles_editor:		; E
	jp editor		;6b6f
niveles_borrar:		; F: borra el mapa; ningun rotulo lo dice
	ld a,008h		;6b72
	call borra_mapa		;6b74
	jp pantalla_de_niveles		;6b77
nishimoto:		; ESC, STOP y RETURN a la vez: escribe NISHIMOTO
	ld hl,0761fh		;6b7a   ; el nombre, con una raya a cada lado
	ld a,00bh		;6b7d   ; once letras
	ld d,014h		;6b7f   ; desde la columna 20
	add a,d			;6b81
	ld (0e86eh),a		;6b82   ; columna donde acaba el texto
	ld e,012h		;6b85   ; en la fila de abajo
	call pinta_hasta		;6b87
	jp pantalla_de_niveles		;6b8a
rotulo_marcador:
	push af			;6b8d
	call pinta_puntos		;6b8e
	pop af			;6b91
	ret			;6b92
rotulo_nivel:
	push af			;6b93
	ld a,(0e86ah)		;6b94   ; donde toque escribirlo
	ld d,a			;6b97
	ld a,(0e86bh)		;6b98   ; fila donde se escribe el nivel
	ld e,a			;6b9b
	ld hl,0e88fh		;6b9c   ; el nivel en letras
	call pinta_tres		;6b9f
	pop af			;6ba2
	ret			;6ba3
rotulo_hombres:
	push af			;6ba4
	ld a,(0e86ch)		;6ba5   ; donde toque escribirlos
	ld d,a			;6ba8
	ld a,(0e86dh)		;6ba9   ; fila donde se escriben los hombres
	ld e,a			;6bac
	ld hl,0e895h		;6bad   ; los hombres en letras
	call pinta_tres		;6bb0
	pop af			;6bb3
	ret			;6bb4
pinta_puntos:
	ld hl,0e883h		;6bb5   ; los puntos en letras: cifras altas
	ld d,007h		;6bb8   ; columna 7, fila 17
	ld e,011h		;6bba
pinta_altas:
	ld a,(hl)			;6bbc
	push hl			;6bbd
	call pinta		;6bbe
	pop hl			;6bc1
	inc hl			;6bc2
	inc d			;6bc3
	ld a,00ah		;6bc4   ; tres cifras
	cp d			;6bc6
	jr nz,pinta_altas		;6bc7
	inc hl			;6bc9   ; salta los huecos que hay entre las dos partes
	inc hl			;6bca
pinta_bajas:
	ld a,(hl)			;6bcb
	push hl			;6bcc
	call pinta		;6bcd
	pop hl			;6bd0
	inc hl			;6bd1
	inc d			;6bd2
	ld a,00eh		;6bd3   ; y cuatro
	cp d			;6bd5
	jr nz,pinta_bajas		;6bd6
	ret			;6bd8
pinta_tres:
	ld a,003h		;6bd9   ; tres letras
	add a,d			;6bdb
	ld (0e86eh),a		;6bdc   ; columna donde acaba el texto
pinta_hasta:		; Desde HL hasta la columna de 0xE86E
	ld a,(hl)			;6bdf
	push hl			;6be0
	call pinta		;6be1
	pop hl			;6be4
	inc hl			;6be5
	inc d			;6be6
	ld a,(0e86eh)		;6be7   ; columna donde acaba el texto
	cp d			;6bea
	jr nz,pinta_hasta		;6beb
	ret			;6bed
signo_que_parpadea:
	push af			;6bee
	ld d,003h		;6bef
	ld e,011h		;6bf1
	ld a,(0e877h)		;6bf3   ; parpadeo del cursor
	cp 010h		;6bf6   ; medio tiempo si
	jr c,signo_apagado		;6bf8
	ld a,03fh		;6bfa   ; la interrogacion
	call pinta		;6bfc
	jr fin_signo		;6bff
signo_apagado:
	xor a			;6c01
	call pinta		;6c02
fin_signo:
	pop af			;6c05
	ret			;6c06
cursor:
	push af			;6c07
	ld a,(0e944h)		;6c08   ; columna del cursor
	ld d,a			;6c0b
	ld a,(0e945h)		;6c0c   ; fila del cursor
	ld e,a			;6c0f
	ld a,(0e877h)		;6c10   ; parpadeo del cursor
	cp 010h		;6c13   ; medio tiempo el cursor
	jr c,cursor_pieza		;6c15
	ld a,023h		;6c17
	call pinta		;6c19
	jp fin_cursor		;6c1c
cursor_pieza:
	ld a,(0e9f1h)		;6c1f   ; y medio, lo que hay debajo
	call pinta		;6c22
fin_cursor:
	pop af			;6c25
	ret			;6c26
rotulo_mandatos:
	ld hl,073b7h		;6c27
	call tres_filas		;6c2a
	jp rotulo_hecho		;6c2d
rotulo_niveles:
	ld hl,07417h		;6c30
	call tres_filas		;6c33
	jp rotulo_hecho		;6c36
rotulo_pedir_nivel:
	ld hl,07477h		;6c39
	call tres_filas		;6c3c
	jp rotulo_hecho		;6c3f
rotulo_editor:
	ld a,(0e947h)		;6c42   ; 0 cinta, 0xFF memoria
	or a			;6c45
	jr nz,rotulo_editor_memoria		;6c46   ; cinta o memoria
	ld hl,074d7h		;6c48
	jr pinta_rotulo_editor		;6c4b
rotulo_editor_memoria:
	ld hl,07537h		;6c4d
pinta_rotulo_editor:
	call tres_filas		;6c50
	ld a,(0e9f2h)		;6c53   ; que mas tiene que pintar la interrupcion
	res 0,a		;6c56   ; ya esta pintado
	ld (0e9f2h),a		;6c58   ; que mas tiene que pintar la interrupcion
	jp fin_rotulos		;6c5b
rotulo_hecho:
	ld a,(0e8a2h)		;6c5e   ; que rotulos tiene que pintar la interrupcion
	and 0f8h		;6c61   ; ya esta pintado
	ld (0e8a2h),a		;6c63   ; que rotulos tiene que pintar la interrupcion
	jp fin_rotulos		;6c66
tres_filas:		; Tres filas de 32 letras, desde la 16
	ld d,000h		;6c69
	ld e,010h		;6c6b
una_letra_de_rotulo:
	ld a,(hl)			;6c6d
	push hl			;6c6e
	call pinta		;6c6f
	pop hl			;6c72
	inc hl			;6c73
	inc d			;6c74
	ld a,020h		;6c75   ; 32 columnas
	cp d			;6c77
	jr nz,una_letra_de_rotulo		;6c78
	ld d,000h		;6c7a
	inc e			;6c7c
	ld a,013h		;6c7d   ; hasta la fila 18
	cp e			;6c7f
	jr nz,una_letra_de_rotulo		;6c80
	ret			;6c82
pon_envolvente:
	push af			;6c83
	ld a,00bh		;6c84   ; su periodo
	ld e,000h		;6c86
	call 00093h		;6c88   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00ch		;6c8b
	ld e,001h		;6c8d
	call 00093h		;6c8f   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;6c92   ; y su forma: diente de sierra que se repite
	ld e,008h		;6c94
	call 00093h		;6c96   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;6c99
	ret			;6c9a
son_morir:
	ld a,008h		;6c9b   ; a todo volumen
	ld e,00fh		;6c9d
	call 00093h		;6c9f   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e879h)		;6ca2   ; tono del sonido de morir
	ld e,a			;6ca5
	ld l,002h		;6ca6   ; baja de dos en dos
	ld h,064h		;6ca8   ; hasta 100
	call baja_el_tono		;6caa   ; escribe el tono
	ld (0e879h),a		;6cad   ; tono del sonido de morir
	jp nz,fin_sonido		;6cb0
	ld a,0a0h		;6cb3   ; terminado: se repone
	ld (0e879h),a		;6cb5   ; tono del sonido de morir
	jp calla_y_repone		;6cb8
son_oro:
	ld a,(0e878h)		;6cbb   ; cuenta de tres cuadros del sonido
	and a			;6cbe
	jp nz,fin_sonido		;6cbf   ; uno de cada tres cuadros
	call pon_envolvente		;6cc2
	ld a,008h		;6cc5   ; el volumen, con la envolvente
	ld e,010h		;6cc7
	call 00093h		;6cc9   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87ah)		;6ccc   ; tono del sonido del oro
	ld e,a			;6ccf
	ld l,001h		;6cd0   ; de uno en uno
	ld h,02eh		;6cd2   ; hasta 46
	call baja_el_tono		;6cd4   ; escribe el tono
	ld (0e87ah),a		;6cd7   ; tono del sonido del oro
	jp nc,fin_sonido		;6cda
	ld a,032h		;6cdd
	ld (0e87ah),a		;6cdf   ; tono del sonido del oro
	ld a,(0e8a3h)		;6ce2   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	res 1,a		;6ce5   ; terminado
	ld (0e8a3h),a		;6ce7   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	jp fin_sonido		;6cea
son_cavar:
	ld a,(0e878h)		;6ced   ; cuenta de tres cuadros del sonido
	and a			;6cf0
	jp nz,fin_sonido		;6cf1   ; uno de cada tres cuadros
	ld a,008h		;6cf4   ; el volumen, con la envolvente
	ld e,010h		;6cf6
	call 00093h		;6cf8   ; BIOS WRTPSG - Writes data to PSG-register
	call pon_envolvente		;6cfb
	ld e,03ch		;6cfe   ; dura mas cuanto mas lento va el juego
	ld a,(0e861h)		;6d00   ; cuadros por paso: cuanto menos, mas rapido
	add a,e			;6d03
	ld h,a			;6d04
	ld a,(0e861h)		;6d05   ; cuadros por paso: cuanto menos, mas rapido
	add a,h			;6d08
	ld l,a			;6d09
	xor a			;6d0a
	call 00093h		;6d0b   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e8a3h)		;6d0e   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	rla			;6d11   ; bit 7: hay que cortar
	jp c,son_cavar_fin		;6d12
	ld a,(0e87bh)		;6d15   ; tono del sonido de cavar
	inc a			;6d18
	ld (0e87bh),a		;6d19   ; tono del sonido de cavar
	cp h			;6d1c   ; primera parte, un tono fijo
	jp c,fin_sonido		;6d1d
	ld e,064h		;6d20   ; segunda, otro mas grave
	xor a			;6d22
	call 00093h		;6d23   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87bh)		;6d26   ; tono del sonido de cavar
	cp l			;6d29
	jp nz,fin_sonido		;6d2a
son_cavar_fin:
	ld a,03ch		;6d2d
	ld (0e87bh),a		;6d2f   ; tono del sonido de cavar
	ld a,(0e8a3h)		;6d32   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	res 2,a		;6d35
	ld (0e8a3h),a		;6d37   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	jp fin_sonido		;6d3a
son_nivel_hecho:
	ld a,(0e878h)		;6d3d   ; cuenta de tres cuadros del sonido
	and a			;6d40
	jp nz,fin_sonido		;6d41   ; uno de cada tres cuadros
	ld a,008h		;6d44   ; a todo volumen
	ld e,00fh		;6d46
	call 00093h		;6d48   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87ch)		;6d4b   ; tono del sonido de nivel hecho
	ld e,a			;6d4e
	ld l,005h		;6d4f   ; de cinco en cinco
	ld h,028h		;6d51   ; hasta 40
	call baja_el_tono		;6d53   ; escribe el tono
	ld (0e87ch),a		;6d56   ; tono del sonido de nivel hecho
	jp nc,fin_sonido		;6d59
	call calla		;6d5c
	ld a,0ffh		;6d5f
	ld (0e87ch),a		;6d61   ; tono del sonido de nivel hecho
	jp calla_y_repone		;6d64
son_caer:
	ld a,(0e878h)		;6d67   ; cuenta de tres cuadros del sonido
	and a			;6d6a
	jp nz,fin_sonido		;6d6b   ; uno de cada tres cuadros
	ld a,008h		;6d6e   ; el volumen, con la envolvente
	ld e,010h		;6d70
	call 00093h		;6d72   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;6d75
	ld e,008h		;6d77
	call 00093h		;6d79   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;6d7c   ; en triangulo
	ld e,00eh		;6d7e
	call 00093h		;6d80   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87dh)		;6d83   ; tono del sonido de caer
	ld e,a			;6d86
	xor a			;6d87
	call 00093h		;6d88   ; BIOS WRTPSG - Writes data to PSG-register
	nop			;6d8b
	inc e			;6d8c   ; cada vez mas grave
	ld a,e			;6d8d
	ld (0e87dh),a		;6d8e   ; tono del sonido de caer
	ld a,(0e8a3h)		;6d91   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	rla			;6d94   ; hasta que otro lo calle
	jp nc,fin_sonido		;6d95
	ld a,03ch		;6d98
	ld (0e87dh),a		;6d9a   ; tono del sonido de caer
	ld a,(0e8a3h)		;6d9d   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	res 4,a		;6da0
	ld (0e8a3h),a		;6da2   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	jp fin_sonido		;6da5
son_atrapado:
	ld a,(0e878h)		;6da8   ; cuenta de tres cuadros del sonido
	and a			;6dab
	jp nz,fin_sonido		;6dac   ; uno de cada tres cuadros
	call pon_envolvente		;6daf
	ld a,008h		;6db2   ; el volumen, con la envolvente
	ld e,010h		;6db4
	call 00093h		;6db6   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87eh)		;6db9   ; tono del sonido de guardia atrapado
	ld e,a			;6dbc
	ld l,001h		;6dbd   ; de uno en uno
	ld h,0fdh		;6dbf   ; hasta 253: son dos pasos
	call baja_el_tono		;6dc1   ; escribe el tono
	ld (0e87eh),a		;6dc4   ; tono del sonido de guardia atrapado
	jp nc,fin_sonido		;6dc7
	ld a,0ffh		;6dca
	ld (0e87eh),a		;6dcc   ; tono del sonido de guardia atrapado
	ld a,(0e8a3h)		;6dcf   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	res 5,a		;6dd2   ; terminado
	ld (0e8a3h),a		;6dd4   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	jp fin_sonido		;6dd7
baja_el_tono:		; Escribe el tono de E y le quita L; el acarreo dice si paso de H
	xor a			;6dda
	call 00093h		;6ddb   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,e			;6dde
	sub l			;6ddf
	ld e,a			;6de0
	cp h			;6de1
	ld a,e			;6de2
	ret			;6de3
calla:
	xor a			;6de4
	ld (0e8a3h),a		;6de5   ; sonidos: 0 morir, 1 oro, 2 cavar, 3 nivel hecho, 4 caer, 5 guardia atrapado
	ld a,008h		;6de8   ; volumen a cero
	ld e,000h		;6dea
	call 00093h		;6dec   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;6def
busca_tecla:		; A entradas de cuatro bytes: teclas, fila y rutina
	push af			;6df0
	ld a,(hl)			;6df1
	cp c			;6df2   ; esas teclas, y ninguna mas
	inc hl			;6df3
	jr nz,tecla_siguiente		;6df4
	ld a,(hl)			;6df6
	cp b			;6df7   ; en esa fila
	jr nz,tecla_siguiente		;6df8
	pop af			;6dfa
	inc hl			;6dfb
	ld e,(hl)			;6dfc
	inc hl			;6dfd
	ld d,(hl)			;6dfe
	ex de,hl			;6dff
	jp (hl)			;6e00   ; a su rutina
tecla_siguiente:
	pop af			;6e01
	inc hl			;6e02   ; lo que queda de esta entrada
	inc hl			;6e03
	inc hl			;6e04
	dec a			;6e05
	jr nz,busca_tecla		;6e06
	ex de,hl			;6e08
	jp (hl)			;6e09   ; ninguna: a donde dijera DE
numero_a_letras:		; HL en DE: signo y cinco cifras
	bit 7,h		;6e0a
	jp nz,numero_negativo		;6e0c   ; negativo
	ld a,020h		;6e0f   ; un hueco en vez del signo
	ld (de),a			;6e11
cinco_cifras:
	inc de			;6e12
	ld bc,02710h		;6e13   ; decenas de millar
	call una_cifra		;6e16   ; la cuenta
	ld bc,003e8h		;6e19   ; millares
	call una_cifra		;6e1c   ; la cuenta
	ld bc,00064h		;6e1f   ; centenas
	call una_cifra		;6e22   ; la cuenta
	ld bc,0000ah		;6e25   ; decenas
	call una_cifra		;6e28   ; la cuenta
	ld a,l			;6e2b   ; y unidades
	add a,030h		;6e2c
	ld (de),a			;6e2e
	ret			;6e2f
numero_negativo:
	ld a,02dh		;6e30   ; el signo menos
	ld (de),a			;6e32
	push de			;6e33
	ld de,00000h		;6e34
	ex de,hl			;6e37   ; y le cambia el signo
	xor a			;6e38
	sbc hl,de		;6e39
	pop de			;6e3b
	jp cinco_cifras		;6e3c
una_cifra:
	xor a			;6e3f
resta_y_cuenta:
	sbc hl,bc		;6e40
	jp m,cifra_lista		;6e42
	inc a			;6e45
	jr resta_y_cuenta		;6e46
cifra_lista:
	add hl,bc			;6e48   ; la ultima sobraba
	add a,030h		;6e49
	ld (de),a			;6e4b
	inc de			;6e4c
	ret			;6e4d
pitido:		; B veces
	ld a,008h		;6e4e   ; a todo volumen
	ld e,00fh		;6e50
	call 00093h		;6e52   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;6e55   ; el tono
	ld e,03ch		;6e56
	call 00093h		;6e58   ; BIOS WRTPSG - Writes data to PSG-register
	call pon_envolvente		;6e5b   ; y la envolvente, que alarga la espera
	djnz pitido		;6e5e
	ret			;6e60
borra_los_huecos:
	ld hl,0e600h		;6e61   ; los huecos abiertos: tiempo, fila y columna, hasta 27
borra_un_hueco:
	xor a			;6e64   ; a cero
	ld (hl),a			;6e65
	inc l			;6e66
	ld a,07fh		;6e67   ; 128 bytes
	cp l			;6e69
	jr nc,borra_un_hueco		;6e6a
	ret			;6e6c
cambia_de_nivel:
	call cierra_en_espiral		;6e6d   ; se cierra en espiral
	ld a,000h		;6e70
	ld (0e9f4h),a		;6e72   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call carga_y_pinta		;6e75
	call abre_en_espiral		;6e78   ; y se abre con el nuevo
	ret			;6e7b
pinta_mapa_viejo:		; Version anterior de lo de abajo: nadie la llama
	call vdp_sin_avisos		;6e7c   ; sin interrupciones
	call quita_sprites		;6e7f
	call borra_los_huecos		;6e82   ; sin huecos
	call prepara_mapa		;6e85   ; el mapa
	call borra_si_no_vale		;6e88
	call pinta_mapa		;6e8b   ; a la pantalla
	call vdp_con_avisos		;6e8e
	ret			;6e91
carga_y_pinta:
	call vdp_sin_avisos		;6e92
	call quita_sprites		;6e95
	call borra_los_huecos		;6e98   ; sin huecos
	call prepara_mapa		;6e9b   ; el mapa
	call pinta_nivel		;6e9e   ; y a la pantalla
	ld a,(0e8a4h)		;6ea1   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	or 001h		;6ea4
	ld (0e8a4h),a		;6ea6   ; avisos: 0 mover sprites, 1 jugador parpadeando, 2 sin marcador, 7 sin sprites
	call vdp_con_avisos		;6ea9
	ret			;6eac
nivel_sin_acabar:		; Le falta el jugador o los guardias
	pop de			;6ead   ; tira una vuelta de la pila
	ld a,001h		;6eae   ; al nivel 1
	ld (0e866h),a		;6eb0   ; nivel
	call quita_sprites		;6eb3
	call pinta_mapa		;6eb6   ; el mapa vacio
	ld hl,03801h		;6eb9   ; esta la pantalla cerrada?
	call 0004ah		;6ebc   ; BIOS RDVRM - Reads the content of VRAM
	ld c,000h		;6ebf
	cp c			;6ec1
	call z,abre_en_espiral		;6ec2   ; se abre en espiral
	ld hl,06955h		;6ec5
	ld (0fd9bh),hl		;6ec8
	call vdp_con_avisos		;6ecb
	halt			;6ece
	jp pantalla_de_niveles		;6ecf   ; a la pantalla de niveles
pide_nivel:		; Tres cifras y RETURN
	call vdp_con_avisos		;6ed2
	ld a,(0e866h)		;6ed5   ; nivel
	ld ix,0e946h		;6ed8   ; el ultimo que cabe
	cp (ix+000h)		;6edc   ; pasado el ultimo, se queda en el
	jp c,pide_nivel_pinta		;6edf
	ld a,(ix+000h)		;6ee2
	ld (0e866h),a		;6ee5   ; nivel
pide_nivel_pinta:
	call nivel_a_letras		;6ee8
	ld a,(0e88fh)		;6eeb   ; el nivel en letras
	ld (0e9f1h),a		;6eee   ; lo que hay debajo del cursor
pide_nivel_tecla:
	push de			;6ef1
	call espera_que_suelten		;6ef2
	call lee_editor		;6ef5
	pop de			;6ef8
	ld b,03ah		;6ef9
	cp b			;6efb   ; no es una cifra
	jp nc,pide_nivel_tecla		;6efc
	ld b,00dh		;6eff
	cp b			;6f01   ; RETURN
	jp nz,pide_nivel_cifra		;6f02
	ld a,(0e866h)		;6f05   ; nivel
	cp 000h		;6f08   ; el cero no vale
	jp z,pide_nivel_tecla		;6f0a
	ld ix,0e946h		;6f0d   ; el ultimo que cabe
	ld b,(ix+000h)		;6f11
	inc b			;6f14
	cp b			;6f15   ; ni pasar del ultimo
	jp nc,pide_nivel_otra_vez		;6f16
	call vdp_sin_avisos		;6f19
	call quita_el_cursor		;6f1c   ; deja la ultima cifra pintada
	ld a,000h		;6f1f
	ld (0e877h),a		;6f21   ; parpadeo del cursor
	ret			;6f24
pide_nivel_otra_vez:
	xor a			;6f25
	ld (0e866h),a		;6f26   ; nivel
	jp pide_nivel		;6f29
pide_nivel_cifra:
	ld b,030h		;6f2c   ; de letra a numero
	cp b			;6f2e
	jp c,pide_nivel_tecla		;6f2f
	ld b,030h		;6f32
	sub b			;6f34
	ld b,a			;6f35
	ld a,(0e944h)		;6f36   ; columna del cursor
	cp 018h		;6f39   ; cual de las tres es
	jp z,cifra_de_decenas		;6f3b
	jp c,cifra_de_centenas		;6f3e
	ld a,(0e866h)		;6f41   ; nivel
	ld ix,0e946h		;6f44   ; el ultimo que cabe
	ld c,(ix+000h)		;6f48
	inc c			;6f4b
	cp c			;6f4c   ; ya se pasaba: empieza
	jp c,cifra_de_unidades		;6f4d
	ld a,000h		;6f50
	ld (0e866h),a		;6f52   ; nivel
cifra_de_unidades:
	ld a,(0e866h)		;6f55   ; nivel
	add a,b			;6f58
	ld (0e866h),a		;6f59   ; nivel
	jp c,pide_nivel_se_pasa		;6f5c
	ld a,(0e866h)		;6f5f   ; nivel
	ld ix,0e946h		;6f62   ; el ultimo que cabe
	ld c,(ix+000h)		;6f66
	inc c			;6f69
	cp c			;6f6a   ; se pasa
	jp c,pide_nivel_vuelve		;6f6b
pide_nivel_se_pasa:
	ld a,017h		;6f6e
	ld (0e944h),a		;6f70   ; columna del cursor
	ld a,000h		;6f73
	ld (0e866h),a		;6f75   ; nivel
	jp pide_nivel_pinta		;6f78
pide_nivel_vuelve:
	ld a,017h		;6f7b   ; a la primera cifra
	ld (0e944h),a		;6f7d   ; columna del cursor
	call nivel_a_letras		;6f80
	ld a,(0e88fh)		;6f83   ; el nivel en letras
	ld (0e9f1h),a		;6f86   ; lo que hay debajo del cursor
	ld a,(0e891h)		;6f89   ; el nivel en letras
	ld d,019h		;6f8c
	call pinta		;6f8e
	jp pide_nivel_tecla		;6f91
cifra_de_decenas:
	ld a,000h		;6f94
	cp b			;6f96
	jp z,decenas_puestas		;6f97
	ld a,(0e866h)		;6f9a   ; nivel
	add a,00ah		;6f9d   ; diez por cada una
	jp c,decenas_puestas		;6f9f   ; se pasa de 255
	ld (0e866h),a		;6fa2   ; nivel
	djnz cifra_de_decenas		;6fa5
decenas_puestas:
	ld a,(0e866h)		;6fa7   ; nivel
	ld ix,0e946h		;6faa   ; el ultimo que cabe
	ld c,(ix+000h)		;6fae
	inc c			;6fb1
	cp c			;6fb2
	jp c,a_las_unidades		;6fb3
	ld a,018h		;6fb6
	ld (0e944h),a		;6fb8   ; columna del cursor
	jp pide_nivel_tecla		;6fbb
a_las_unidades:
	ld a,019h		;6fbe
	ld (0e944h),a		;6fc0   ; columna del cursor
	call nivel_a_letras		;6fc3
	ld a,(0e891h)		;6fc6   ; el nivel en letras
	ld (0e9f1h),a		;6fc9   ; lo que hay debajo del cursor
	ld a,(0e890h)		;6fcc   ; el nivel en letras
	ld d,018h		;6fcf
	call pinta		;6fd1
	jp pide_nivel_tecla		;6fd4
cifra_de_centenas:
	ld a,002h		;6fd7
	cp b			;6fd9   ; mas de dos no puede ser
	jp c,pide_nivel		;6fda
	ld (0e88fh),a		;6fdd   ; el nivel en letras
	ld a,000h		;6fe0
	ld (0e866h),a		;6fe2   ; nivel
suma_centena:
	ld a,(0e866h)		;6fe5   ; nivel
	add a,064h		;6fe8   ; cien por cada una
	ld (0e866h),a		;6fea   ; nivel
	djnz suma_centena		;6fed
	ld a,018h		;6fef
	ld (0e944h),a		;6ff1   ; columna del cursor
	call nivel_a_letras		;6ff4
	ld a,(0e890h)		;6ff7   ; el nivel en letras
	ld (0e9f1h),a		;6ffa   ; lo que hay debajo del cursor
	ld a,(0e88fh)		;6ffd   ; el nivel en letras
	ld d,017h		;7000
	call pinta		;7002
	jp pide_nivel_tecla		;7005
pregunta_guardar:
	push af			;7008
	ld d,00ch		;7009   ; columna 12
	ld e,012h		;700b
	ld b,00bh		;700d   ; once letras
	ld hl,07597h		;700f
	call pinta_b_letras		;7012
	pop af			;7015
	ret			;7016
pregunta_cargar:
	push af			;7017
	ld d,00ch		;7018   ; columna 12
	ld e,012h		;701a
	ld b,00bh		;701c   ; once letras
	ld hl,075a2h		;701e
	call pinta_b_letras		;7021
	pop af			;7024
	ret			;7025
tres_filas_en_blanco:
	push af			;7026
	ld a,000h		;7027
	ld b,020h		;7029
	ld d,000h		;702b
	ld e,010h		;702d   ; la 16
	call pinta_b_veces		;702f
	ld a,000h		;7032
	ld b,020h		;7034
	ld e,011h		;7036   ; la 17
	ld d,000h		;7038
	call pinta_b_veces		;703a
	ld a,000h		;703d
	ld b,020h		;703f
	ld e,012h		;7041   ; y la 18
	ld d,000h		;7043
	call pinta_b_veces		;7045
	pop af			;7048
	ret			;7049
borra_pregunta:
	push af			;704a
	ld d,00dh		;704b   ; desde la columna 13
	ld e,012h		;704d
	ld b,00bh		;704f   ; once letras
	ld a,000h		;7051   ; nada
	call pinta_b_veces		;7053
	pop af			;7056
	ret			;7057
pinta_b_letras:
	ld a,(hl)			;7058   ; una letra
	push hl			;7059
	push bc			;705a
	call pinta		;705b   ; a la pantalla
	pop bc			;705e
	pop hl			;705f
	inc hl			;7060   ; la siguiente
	inc d			;7061
	djnz pinta_b_letras		;7062
	ret			;7064
pinta_b_veces:		; A, B veces
	push hl			;7065
	push bc			;7066
	call pinta		;7067   ; a la pantalla
	pop bc			;706a
	pop hl			;706b
	inc hl			;706c
	inc d			;706d   ; la columna siguiente
	djnz pinta_b_veces		;706e
	ret			;7070
lee_editor:		; Espera una tecla de las del editor
	call lee_una_fila		;7071
	ld hl,0707fh		;7074   ; la tabla de 21
	ld de,lee_editor		;7077
	ld a,015h		;707a
	jp busca_tecla		;707c

; ----------------------------------------------------------------------
; DATOS teclas_del_editor: Veintiuna: las cifras, los cursores, RETURN, S, R,
;   L, C, M y T
;   0x707f..0x70d3  (84 bytes)
DATA_teclas_del_editor:
	defb 0feh,000h,0d3h,070h,0fdh,000h,0d8h,070h,0fbh,000h,0ddh,070h,0f7h,000h,0e2h,070h	; 707f  ...p...p...p...p
	defb 0efh,000h,0e7h,070h,0dfh,000h,0ech,070h,0bfh,000h,0f1h,070h,07fh,000h,0f6h,070h	; 708f  ...p...p...p...p
	defb 0feh,001h,0fbh,070h,0fdh,001h,000h,071h,07fh,008h,005h,071h,0bfh,008h,014h,071h	; 709f  ...p...q...q...q
	defb 0dfh,008h,00fh,071h,0efh,008h,00ah,071h,07fh,007h,019h,071h,07fh,004h,028h,071h	; 70af  ...q...q...q..(q
	defb 0feh,005h,01eh,071h,0fdh,004h,023h,071h,0feh,003h,02dh,071h,0fbh,004h,032h,071h	; 70bf  ...q..#q..-q..2q
	defb 0fdh,005h,037h,071h	; 70cf

; ======================================================================
; CODIGO 0x70d3..0x73b7  (740 bytes)
; ======================================================================


tecla_0:
	ld a,030h		;70d3
	jp tecla_leida		;70d5
tecla_1:
	ld a,031h		;70d8
	jp tecla_leida		;70da
tecla_2:
	ld a,032h		;70dd
	jp tecla_leida		;70df
tecla_3:
	ld a,033h		;70e2
	jp tecla_leida		;70e4
tecla_4:
	ld a,034h		;70e7
	jp tecla_leida		;70e9
tecla_5:
	ld a,035h		;70ec
	jp tecla_leida		;70ee
tecla_6:
	ld a,036h		;70f1
	jp tecla_leida		;70f3
tecla_7:
	ld a,037h		;70f6
	jp tecla_leida		;70f8
tecla_8:
	ld a,038h		;70fb
	jp tecla_leida		;70fd
tecla_9:
	ld a,039h		;7100
	jp tecla_leida		;7102
tecla_cursor_derecha:
	ld a,01ch		;7105
	jp tecla_leida		;7107
tecla_cursor_izquierda:
	ld a,01dh		;710a
	jp tecla_leida		;710c
tecla_cursor_arriba:
	ld a,01eh		;710f
	jp tecla_leida		;7111
tecla_cursor_abajo:
	ld a,01fh		;7114
	jp tecla_leida		;7116
tecla_return:
	ld a,00dh		;7119
	jp tecla_leida		;711b
tecla_s:
	ld a,053h		;711e
	jp tecla_leida		;7120
tecla_l:
	ld a,04ch		;7123
	jp tecla_leida		;7125
tecla_r:
	ld a,052h		;7128
	jp tecla_leida		;712a
tecla_c:
	ld a,043h		;712d
	jp tecla_leida		;712f
tecla_m:
	ld a,04dh		;7132
	jp tecla_leida		;7134
tecla_t:
	ld a,054h		;7137
	jp tecla_leida		;7139
tecla_leida:
	ret			;713c
quita_el_cursor:
	ld a,(0e944h)		;713d   ; columna del cursor
	ld d,a			;7140
	ld a,(0e945h)		;7141   ; fila del cursor
	ld e,a			;7144
	ld a,(0e9f1h)		;7145   ; lo que hay debajo del cursor
	call pinta		;7148
	ret			;714b
nivel_a_letras:
	push de			;714c
	ld hl,(0e866h)		;714d   ; nivel
	ld de,0e88ch		;7150   ; el nivel en letras
	call numero_a_letras		;7153
	pop de			;7156
	ret			;7157
repite_la_tecla:		; La primera vez espera un segundo; luego, mas corto
	ld a,(0e9f3h)		;7158   ; para que la tecla no se repita en el acto
	cp 000h		;715b
	jp nz,repite_seguido		;715d
	ld b,03ch		;7160   ; 60 cuadros
repite_espera:
	halt			;7162
	push bc			;7163
	call alguna_tecla		;7164
	pop bc			;7167
	cp 0ffh		;7168   ; soltada
	ret z			;716a
	djnz repite_espera		;716b
	jp repite_mira		;716d
repite_seguido:
	ld b,064h		;7170   ; un pitido largo hace de espera
	call pitido		;7172
repite_mira:
	call alguna_tecla		;7175
	cp 0ffh		;7178
	jp nz,repite_cuenta		;717a
	xor a			;717d
	ld (0e9f3h),a		;717e   ; para que la tecla no se repita en el acto
	ret			;7181
repite_cuenta:
	ld a,(0e9f3h)		;7182   ; para que la tecla no se repita en el acto
	inc a			;7185
	ld (0e9f3h),a		;7186   ; para que la tecla no se repita en el acto
	ret			;7189
alguna_tecla:		; A = 0xFF si no hay ninguna
	ld b,009h		;718a
alguna_tecla_fila:
	ld a,b			;718c
	call 00141h		;718d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;7190
	ret nz			;7192   ; esta
	djnz alguna_tecla_fila		;7193
	ret			;7195
cuenta_piezas:		; E = cuantas hay como D
	ld e,000h		;7196
	ld hl,0e400h		;7198   ; el mapa en juego: 32 por 16 casillas, un byte cada una
	ld bc,0e601h		;719b   ; hasta 0xE601: mira dos casillas de mas
cuenta_una:
	ld a,(hl)			;719e
	cp d			;719f
	jp nz,cuenta_siguiente		;71a0
	inc e			;71a3
cuenta_siguiente:
	inc hl			;71a4
	push hl			;71a5
	and a			;71a6   ; ha llegado al final?
	sbc hl,bc		;71a7
	pop hl			;71a9
	jp c,cuenta_una		;71aa
	ret			;71ad
borra_si_no_vale:
	ld a,(0e400h)		;71ae   ; el mapa en juego: 32 por 16 casillas, un byte cada una
	cp 000h		;71b1   ; siempre deberia ser cero
	ret z			;71b3
borra_mapa:
	xor a			;71b4
	ld (0e9f1h),a		;71b5   ; lo que hay debajo del cursor
	ld hl,0e400h		;71b8   ; el mapa en juego: 32 por 16 casillas, un byte cada una
	ld de,0e401h		;71bb   ; el mapa en juego: 32 por 16 casillas, un byte cada una
	ld (hl),000h		;71be
	ld bc,001ffh		;71c0
	ldir		;71c3   ; las 512 casillas
	ret			;71c5
pinta_mapa:
	ld b,010h		;71c6   ; 16 filas
	ld e,000h		;71c8
pinta_mapa_fila:
	ld d,000h		;71ca
pinta_mapa_casilla:
	call casilla_del_mapa		;71cc   ; que hay en esa casilla
	ld a,(hl)			;71cf   ; lo que hay en ella
	push bc			;71d0
	call pinta		;71d1   ; la pinta
	pop bc			;71d4
	inc d			;71d5   ; la columna siguiente
	ld a,020h		;71d6
	cp d			;71d8
	jp nz,pinta_mapa_casilla		;71d9
	inc e			;71dc   ; la fila siguiente
	djnz pinta_mapa_fila		;71dd
	ret			;71df
trae_nivel:
	jp desempaqueta		;71e0
de_fabrica:		; A = 0x42 en los niveles 1 a 50
	ld a,(0e866h)		;71e3   ; nivel
	cp 033h		;71e6   ; el 51
	jr c,si_de_fabrica		;71e8
	xor a			;71ea
	ret			;71eb
si_de_fabrica:
	ld a,042h		;71ec
	ret			;71ee
vuelve_a_jugar:
	call quita_sprites		;71ef
	jp espera_al_jugador		;71f2
final_viejo:		; Otra manera de acabar la partida: nadie la llama
	ld sp,0f000h		;71f5   ; la pila, otra vez vacia
	ld a,(0e868h)		;71f8   ; hombres que quedan
	push bc			;71fb
	ld c,000h		;71fc
	pop bc			;71fe
	cp c			;71ff
	jp z,init		;7200   ; sin hombres, a empezar de cero
	push bc			;7203
	call espera_que_suelten		;7204
	call calla		;7207
	ld hl,03801h		;720a
	call 0004ah		;720d   ; BIOS RDVRM - Reads the content of VRAM
	ld c,000h		;7210   ; la pantalla estaba cerrada?
	cp c			;7212
	call z,abre_en_espiral		;7213
	call vdp_sin_avisos		;7216
	call tres_filas_en_blanco		;7219
	pop bc			;721c
	bit 0,c		;721d
	jp z,cinta_no_preparada		;721f
	ld hl,075adh		;7222   ; RESET WRITE PROTECT
	ld d,009h		;7225
	ld e,011h		;7227
	ld b,015h		;7229
	call pinta_b_letras		;722b
	jp final_viejo_sigue		;722e
cinta_no_preparada:
	ld hl,075c2h		;7231   ; TAPE NO READY
	ld d,009h		;7234
	ld e,011h		;7236
	ld b,011h		;7238
	call pinta_b_letras		;723a
	call espera_sin_interrupcion		;723d
	call quita_sprites		;7240
	ld a,(0e9f4h)		;7243   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	cp 002h		;7246
	jp z,final_viejo_editor		;7248
	call carga_y_pinta		;724b
	jp mandatos		;724e
final_viejo_sigue:
	call espera_sin_interrupcion		;7251
	call quita_sprites		;7254
final_viejo_editor:
	ld a,(0e9f4h)		;7257   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	cp 002h		;725a
	jp nz,final_viejo_juego		;725c
	ld a,000h		;725f
	ld (0e9f4h),a		;7261   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	jp editor_pinta		;7264
final_viejo_juego:
	ld a,000h		;7267
	ld (0e9f4h),a		;7269   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	call tres_filas_en_blanco		;726c
	call pinta_parte_de_abajo		;726f
	call pinta_hombres_y_nivel		;7272
	jp fin_del_letrero		;7275
espera_sin_interrupcion:
	ld hl,0fd9ah		;7278   ; quita el gancho mientras tanto
	ld a,0c9h		;727b
	ld (hl),a			;727d
	call vdp_con_avisos		;727e
	halt			;7281
	call espera_soltar_viejo		;7282
	ld hl,0fd9ah		;7285   ; y lo repone
	ld a,0c3h		;7288
	ld (hl),a			;728a
	ret			;728b
espera_soltar_viejo:
	ld b,009h		;728c   ; nueve filas
	xor a			;728e
mira_soltar_viejo:
	push af			;728f
	call 00141h		;7290   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;7293
	pop af			;7295
	ret nz			;7296
	inc sp			;7297   ; ojo: sube la pila un byte de mas en cada vuelta
	djnz mira_soltar_viejo		;7298
	jr espera_soltar_viejo		;729a
nada_3:		; Anulada: le pusieron un `ret` delante
	ret			;729c
lo_que_hacia_nada_3:
	ld a,000h		;729d   ; no venia de ningun sitio
	ld (0e9f4h),a		;729f   ; de donde se viene: 2 de la cinta, 8 de mirar niveles
	ret			;72a2
aviso_de_fabrica:		; THIS IS MASTER LEVEL
	call vdp_sin_avisos		;72a3
	call tres_filas_en_blanco		;72a6   ; tres filas en blanco
	ld hl,075d3h		;72a9   ; el aviso, 22 letras
	ld d,009h		;72ac
	ld e,011h		;72ae
	ld b,016h		;72b0
	call pinta_b_letras		;72b2
	ld b,001h		;72b5   ; un rato
aviso_espera:
	push bc			;72b7   ; un pitido hace de pausa
	call pitido		;72b8
	pop bc			;72bb
	djnz aviso_espera		;72bc
	call quita_sprites		;72be   ; sin sprites
	jp editor_pinta		;72c1   ; y al editor
desempaqueta:		; Dos casillas por byte: la mitad baja, primero
	call donde_esta_el_nivel		;72c4   ; donde esta el nivel
	ld de,0e400h		;72c7   ; el mapa en juego: 32 por 16 casillas, un byte cada una
	ld b,000h		;72ca   ; 256 bytes
desempaqueta_byte:
	ld a,(hl)			;72cc
	ld c,a			;72cd
	and 00fh		;72ce   ; la baja
	ld (de),a			;72d0
	inc de			;72d1
	ld a,c			;72d2
	rlca			;72d3   ; y la alta
	rlca			;72d4
	rlca			;72d5
	rlca			;72d6
	and 00fh		;72d7
	ld (de),a			;72d9
	inc hl			;72da
	inc de			;72db
	djnz desempaqueta_byte		;72dc
	ret			;72de
empaqueta:
	call donde_esta_el_nivel		;72df   ; donde va
	ex de,hl			;72e2
	ld hl,0e400h		;72e3   ; el mapa en juego: 32 por 16 casillas, un byte cada una
	ld b,000h		;72e6
empaqueta_byte:
	ld a,(hl)			;72e8
	inc hl			;72e9
	and 00fh		;72ea   ; la baja
	ld c,a			;72ec
	ld a,(hl)			;72ed
	add a,a			;72ee   ; la alta, a su sitio
	add a,a			;72ef
	add a,a			;72f0
	add a,a			;72f1
	or c			;72f2
	ld (de),a			;72f3
	inc hl			;72f4
	inc de			;72f5
	djnz empaqueta_byte		;72f6
	ret			;72f8
donde_esta_el_nivel:		; HL = sus 256 bytes
	ld a,(0e866h)		;72f9   ; nivel
	cp 033h		;72fc   ; los 50 de fabrica
	jr c,nivel_de_fabrica		;72fe
	ld ix,0e946h		;7300   ; el ultimo que cabe
	ld b,(ix+000h)		;7304
	inc b			;7307   ; pasado el ultimo no hay nada
	cp b			;7308
	ret nc			;7309
	cp 038h		;730a   ; del 51 al 55
	jr c,nivel_en_ram		;730c
	ld hl,0c000h		;730e   ; del 56 en adelante, en la memoria ampliada
	sub 037h		;7311
	jr cuenta_niveles		;7313
nivel_de_fabrica:
	ld hl,08e00h		;7315
	jr cuenta_niveles		;7318
nivel_en_ram:
	ld hl,0ea00h		;731a   ; niveles 51 a 55, en RAM
	sub 032h		;731d
cuenta_niveles:
	dec a			;731f   ; 256 bytes cada uno
	add a,h			;7320
	ld h,a			;7321
	ret			;7322
lee_cinta:		; BC bytes a HL; A = 0 si algo falla
	and a			;7323
	di			;7324
	exx			;7325
	call 000e1h		;7326   ; BIOS TAPION - Reads the header block after turning the cassette motor on | espera la cabecera
	exx			;7329
	jr c,falla_al_leer		;732a   ; ha fallado
lee_byte_de_cinta:
	and a			;732c
	exx			;732d
	call 000e4h		;732e   ; BIOS TAPIN - Reads data from the tape | un byte
	exx			;7331
	jr c,falla_al_leer		;7332
	ld (hl),a			;7334
	inc hl			;7335
	dec bc			;7336
	ld a,b			;7337
	or c			;7338
	jr nz,lee_byte_de_cinta		;7339
	call 000e7h		;733b   ; BIOS TAPIOF - Stops reading from the tape | para el motor
	ld a,001h		;733e
	ei			;7340
	ret			;7341
falla_al_leer:
	call 000e7h		;7342   ; BIOS TAPIOF - Stops reading from the tape
	xor a			;7345
	ei			;7346
	ret			;7347
graba_cinta:		; BC bytes de HL; A dice si la cabecera es larga
	and a			;7348
	di			;7349
	exx			;734a
	call 000eah		;734b   ; BIOS TAPOON - Turns on the cassette motor and writes the header | la cabecera
	exx			;734e
	jr c,falla_al_grabar		;734f   ; ha fallado
graba_byte:
	and a			;7351
	ld a,(hl)			;7352
	exx			;7353
	call 000edh		;7354   ; BIOS TAPOUT - Writes data on the tape | un byte
	exx			;7357
	jr c,falla_al_grabar		;7358
	inc hl			;735a
	dec bc			;735b
	ld a,b			;735c
	or c			;735d
	jr nz,graba_byte		;735e
	call 000f0h		;7360   ; BIOS TAPOOF - Stops writing on the tape | para el motor
	ld a,001h		;7363
	ei			;7365
	ret			;7366
falla_al_grabar:
	call 000f0h		;7367   ; BIOS TAPOOF - Stops writing on the tape
	xor a			;736a
	ei			;736b
	ret			;736c
mira_la_memoria:		; Con RAM tambien en 0xC000 caben 30 niveles propios mas
	ld hl,0c000h		;736d
	ld b,010h		;7370   ; prueba 16 bytes
prueba_un_byte:
	xor a			;7372
	ld c,0ffh		;7373   ; todo unos
	ld (hl),c			;7375
	ld a,(hl)			;7376
	cp c			;7377   ; sale lo mismo que entro?
	jp nz,sin_memoria		;7378
	xor a			;737b
	ld c,055h		;737c   ; 01010101
	ld (hl),c			;737e
	ld a,(hl)			;737f
	cp c			;7380   ; sale lo mismo que entro?
	jp nz,sin_memoria		;7381
	xor a			;7384
	ld c,0aah		;7385   ; 10101010
	ld (hl),c			;7387
	ld a,(hl)			;7388
	cp c			;7389   ; sale lo mismo que entro?
	jp nz,sin_memoria		;738a
	inc hl			;738d
	djnz prueba_un_byte		;738e
	xor a			;7390   ; hay: ocho kilobytes a cero
	ld hl,0c000h		;7391
	ld de,0c001h		;7394
	ld bc,01fffh		;7397
	ld (hl),a			;739a
	ldir		;739b
	ld a,055h		;739d   ; 85 niveles
	ld (0e946h),a		;739f   ; ultimo nivel que cabe: 55 u 85
	ret			;73a2
sin_memoria:
	ld a,037h		;73a3   ; 55 niveles
	ld (0e946h),a		;73a5   ; ultimo nivel que cabe: 55 u 85
	ret			;73a8
pausa_larga:		; E veces 2000 vueltas
	push bc			;73a9
	ld bc,007d0h		;73aa
pausa_larga_vuelta:
	dec bc			;73ad   ; 2000 vueltas...
	ld a,b			;73ae
	or c			;73af
	jr nz,pausa_larga_vuelta		;73b0
	dec e			;73b2   ; ...E veces
	jr nz,pausa_larga		;73b3
	pop bc			;73b5
	ret			;73b6

; ----------------------------------------------------------------------
; DATOS rotulo_mandatos_texto: Tres filas de 32 letras. La barra es un espacio
;   0x73b7..0x7417  (96 bytes)
DATA_rotulo_mandatos_texto:
	defb 02fh,02fh,043h,04fh,04dh,04dh,041h,04eh,044h,05ch,041h,03ah,041h,042h,04fh,052h	; 73b7  //COMMAND\A:ABOR
	defb 054h,02fh,04ch,03ah,053h,04ch,04fh,057h,02fh,048h,03ah,046h,041h,053h,054h,02fh	; 73c7  T/L:SLOW/H:FAST/
	defb 02fh,02fh,03eh,03fh,02fh,02fh,02fh,02fh,02fh,05ch,049h,03ah,049h,04eh,043h,02fh	; 73d7  //>?/////\I:INC/
	defb 04eh,03ah,04eh,045h,058h,054h,02fh,045h,053h,043h,03ah,050h,04ch,041h,059h,02fh	; 73e7  N:NEXT/ESC:PLAY/
	defb 02fh,02fh,04dh,045h,04eh,02fh,02fh,02fh,02fh,05ch,053h,03ah,053h,04fh,055h,04eh	; 73f7  //MEN////\S:SOUN
	defb 044h,02fh,043h,03ah,043h,04fh,04dh,04dh,041h,04eh,044h,02fh,02fh,02fh,02fh,02fh	; 7407  D/C:COMMAND/////

; ----------------------------------------------------------------------
; DATOS rotulo_niveles_texto
;   0x7417..0x7477  (96 bytes)
DATA_rotulo_niveles_texto:
	defb 02fh,02fh,043h,04fh,04dh,04dh,041h,04eh,044h,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7417  //COMMAND///////
	defb 02fh,02fh,02fh,02fh,02fh,02fh,04ch,045h,056h,045h,04ch,02fh,02fh,02fh,02fh,02fh	; 7427  //////LEVEL/////
	defb 02fh,02fh,02fh,02fh,050h,03ah,050h,04ch,041h,059h,02fh,03ch,03ah,03bh,03ah,053h	; 7437  ////P:PLAY/<:;:S
	defb 043h,041h,04eh,02fh,052h,03ah,052h,045h,043h,041h,04ch,04ch,02fh,02fh,02fh,02fh	; 7447  CAN/R:RECALL////
	defb 02fh,02fh,02fh,02fh,045h,03ah,045h,044h,049h,054h,04fh,052h,02fh,02fh,02fh,02fh	; 7457  ////E:EDITOR////
	defb 02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7467  ////////////////

; ----------------------------------------------------------------------
; DATOS rotulo_pedir_texto: PLAY LEVEL? [1-85]
;   0x7477..0x74d7  (96 bytes)
DATA_rotulo_pedir_texto:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7477  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7487  ................
	defb 02fh,02fh,050h,04ch,041h,059h,02fh,04ch,045h,056h,045h,04ch,03fh,02fh,05bh,031h	; 7497  //PLAY/LEVEL?/[1
	defb 02dh,038h,035h,05dh,03ah,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 74a7  -85]:///////////
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74b7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 74c7  ................

; ----------------------------------------------------------------------
; DATOS rotulo_cinta_texto: Cada cifra con la pieza que pone
;   0x74d7..0x7537  (96 bytes)
DATA_rotulo_cinta_texto:
	defb 02fh,02fh,030h,000h,02fh,031h,001h,02fh,032h,002h,02fh,033h,003h,02fh,034h,004h	; 74d7  //0./1./2./3./4.
	defb 02fh,035h,005h,02fh,036h,006h,02fh,037h,007h,02fh,038h,008h,02fh,039h,009h,02fh	; 74e7  /5./6./7./8./9./
	defb 02fh,02fh,054h,041h,050h,045h,02fh,053h,03ah,053h,041h,056h,045h,02fh,04ch,03ah	; 74f7  //TAPE/S:SAVE/L:
	defb 04ch,04fh,041h,044h,02fh,043h,03ah,043h,04ch,052h,02fh,052h,03ah,052h,045h,054h	; 7507  LOAD/C:CLR/R:RET
	defb 02fh,02fh,04dh,03ah,04dh,045h,04dh,04fh,052h,059h,02fh,02fh,02fh,02fh,02fh,02fh	; 7517  //M:MEMORY//////
	defb 02fh,02fh,04ch,045h,056h,045h,04ch,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7527  //LEVEL/////////

; ----------------------------------------------------------------------
; DATOS rotulo_memoria_texto
;   0x7537..0x7597  (96 bytes)
DATA_rotulo_memoria_texto:
	defb 02fh,02fh,030h,000h,02fh,031h,001h,02fh,032h,002h,02fh,033h,003h,02fh,034h,004h	; 7537  //0./1./2./3./4.
	defb 02fh,035h,005h,02fh,036h,006h,02fh,037h,007h,02fh,038h,008h,02fh,039h,009h,02fh	; 7547  /5./6./7./8./9./
	defb 02fh,02fh,04dh,045h,04dh,02fh,02fh,053h,03ah,053h,041h,056h,045h,02fh,04ch,03ah	; 7557  //MEM//S:SAVE/L:
	defb 04ch,04fh,041h,044h,02fh,043h,03ah,043h,04ch,052h,02fh,052h,03ah,052h,045h,054h	; 7567  LOAD/C:CLR/R:RET
	defb 02fh,02fh,054h,03ah,054h,041h,050h,045h,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7577  //T:TAPE////////
	defb 02fh,02fh,04ch,045h,056h,045h,04ch,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7587  //LEVEL/////////

; ----------------------------------------------------------------------
; DATOS texto_save_level
;   0x7597..0x75a2  (11 bytes)
DATA_texto_save_level:
	defb 053h,041h,056h,045h,02fh,04ch,045h,056h,045h,04ch,03fh	; 7597  SAVE/LEVEL?

; ----------------------------------------------------------------------
; DATOS texto_load_level
;   0x75a2..0x75ad  (11 bytes)
DATA_texto_load_level:
	defb 04ch,04fh,041h,044h,02fh,04ch,045h,056h,045h,04ch,03fh	; 75a2  LOAD/LEVEL?

; ----------------------------------------------------------------------
; DATOS texto_reset_write_protect: Solo lo usa el codigo viejo
;   0x75ad..0x75c2  (21 bytes)
DATA_texto_reset_write_protect:
	defb 00fh,052h,045h,053h,045h,054h,02fh,057h,052h,049h,054h,045h,02fh,050h,052h,04fh	; 75ad  .RESET/WRITE/PRO
	defb 054h,045h,043h,054h,00fh	; 75bd

; ----------------------------------------------------------------------
; DATOS texto_tape_no_ready: Solo lo usa el codigo viejo
;   0x75c2..0x75d3  (17 bytes)
DATA_texto_tape_no_ready:
	defb 00fh,054h,041h,050h,045h,02fh,02fh,04eh,04fh,02fh,02fh,052h,045h,041h,044h,059h	; 75c2  .TAPE//NO//READY
	defb 00fh	; 75d2

; ----------------------------------------------------------------------
; DATOS texto_this_is_master_level
;   0x75d3..0x75e9  (22 bytes)
DATA_texto_this_is_master_level:
	defb 00fh,054h,048h,049h,053h,02fh,049h,053h,02fh,04dh,041h,053h,054h,045h,052h,02fh	; 75d3  .THIS/IS/MASTER/
	defb 04ch,045h,056h,045h,04ch,00fh	; 75e3

; ----------------------------------------------------------------------
; DATOS texto_not_level: Nadie lo lee: iba delante de LODE RUNNER
;   0x75e9..0x75f3  (10 bytes)
DATA_texto_not_level:
	defb 04eh,04fh,054h,02fh,02fh,04ch,045h,056h,045h,04ch	; 75e9  NOT//LEVEL

; ----------------------------------------------------------------------
; DATOS texto_record: LODE RUNNER, una raya y HI-SCORE entre dos adornos. Y
;   /NISHIMOTO/, que solo sale con las tres teclas de 0x6A57
;   0x75f3..0x762a  (55 bytes)
DATA_texto_record:
	defb 02fh,02fh,04ch,04fh,044h,045h,02fh,052h,055h,04eh,04eh,045h,052h,0d9h,02fh,02fh	; 75f3  //LODE/RUNNER.//
	defb 02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,0d9h,0e9h,0eah,02fh,02fh	; 7603  ///////////...//
	defb 048h,049h,02dh,053h,043h,04fh,052h,045h,02fh,02fh,0e9h,0eah,02fh,04eh,049h,053h	; 7613  HI-SCORE//../NIS
	defb 048h,049h,04dh,04fh,054h,04fh,02fh	; 7623

; ----------------------------------------------------------------------
; DATOS letrero_de_fin: Seis dibujos de dos filas de diez: el letrero de GAME
;   OVER visto mientras gira
;   0x762a..0x76a2  (120 bytes)
DATA_letrero_de_fin:
	defb 089h,060h,061h,062h,063h,064h,065h,066h,067h,088h,08bh,090h,090h,090h,090h,090h	; 762a  .`abcdefg.......
	defb 090h,090h,090h,08ah,08dh,070h,071h,072h,073h,074h,075h,076h,077h,08ch,000h,091h	; 763a  .....pqrstuvw...
	defb 091h,091h,091h,091h,091h,091h,091h,000h,08fh,080h,081h,082h,083h,084h,085h,086h	; 764a  ................
	defb 087h,08eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,092h,092h,092h	; 765a  ................
	defb 092h,092h,092h,092h,092h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 766a  ................
	defb 08dh,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh,08ch,000h,091h,091h,091h,091h,091h	; 767a  .xyz{|}~........
	defb 091h,091h,091h,000h,089h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh,088h,08bh,090h	; 768a  .....hijklmno...
	defb 090h,090h,090h,090h,090h,090h,090h,08ah	; 769a  ........

; ----------------------------------------------------------------------
; DATOS dibujos: 256 dibujos de 8 por 10. A partir del 14 van las figuras de
;   sprite
;   0x76a2..0x80a2  (2560 bytes)
DATA_dibujos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,081h,081h,0e7h,0e7h	; 76a2  ................
	defb 0e7h,0e7h,0ffh,000h,0fbh,0fbh,0fbh,0fbh,000h,0dfh,0dfh,0dfh,0dfh,000h,0ffh,0ffh	; 76b2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,000h,000h,000h,000h,000h,000h	; 76c2  ................
	defb 000h,000h,041h,041h,07fh,041h,041h,041h,041h,07fh,041h,041h,040h,040h,07fh,041h	; 76d2  ..AA.AAAA.AA@@.A
	defb 001h,001h,041h,07fh,040h,040h,000h,000h,000h,000h,03ch,03ch,03ch,03ch,03ch,000h	; 76e2  ..A.@@....<<<<<.
	defb 000h,030h,030h,01ch,032h,048h,008h,016h,010h,010h,000h,00ch,00ch,038h,04ch,012h	; 76f2  .00.2H.......8L.
	defb 010h,068h,008h,008h,000h,000h,000h,000h,000h,081h,081h,0c3h,0e7h,000h,081h,081h	; 7702  .h..............
	defb 081h,0c3h,000h,0c3h,0c3h,0dfh,0dfh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h	; 7712  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7722  ................
	defb 000h,030h,078h,0fch,000h,000h,000h,000h,000h,038h,07ch,0feh,0feh,0feh,000h,000h	; 7732  .0x......8|.....
	defb 000h,00ch,00ch,038h,04ch,012h,010h,068h,008h,008h,000h,00ch,00ch,008h,01ch,02ah	; 7742  ...8L..h.......*
	defb 00ch,01ch,028h,010h,000h,00ch,00ch,03ah,04ch,008h,00ch,012h,022h,040h,000h,030h	; 7752  ..(....:L..."@.0
	defb 030h,01ch,032h,048h,008h,016h,010h,010h,000h,030h,030h,010h,038h,054h,030h,038h	; 7762  0.2H.....00.8T08
	defb 014h,008h,000h,030h,030h,05ch,032h,010h,030h,048h,044h,002h,042h,05ah,05ah,052h	; 7772  ...00\2.0HD.BZZR
	defb 03ch,018h,018h,028h,048h,050h,002h,01ah,01ah,014h,038h,058h,018h,014h,012h,010h	; 7782  <..(HP....8X....
	defb 040h,058h,05ah,032h,01ch,018h,018h,014h,014h,024h,042h,05ah,05ah,04ah,03ch,018h	; 7792  @XZ2.....$BZZJ<.
	defb 018h,014h,012h,00ah,040h,058h,058h,028h,01ch,01ah,018h,028h,048h,008h,002h,01ah	; 77a2  ....@XX(...(H...
	defb 05ah,04ch,038h,018h,018h,028h,028h,024h,000h,018h,058h,078h,01ah,01eh,038h,064h	; 77b2  ZL8..(($..Xx..8d
	defb 004h,006h,000h,018h,018h,05ah,07eh,018h,018h,024h,024h,066h,000h,018h,01ah,01eh	; 77c2  .....Z~..$$f....
	defb 058h,078h,01ch,026h,020h,060h,042h,05ah,05ah,052h,03ch,018h,018h,018h,024h,044h	; 77d2  Xx.& `BZZR<...$D
	defb 000h,030h,030h,010h,038h,054h,0b0h,038h,014h,010h,000h,00ch,00ch,008h,01ch,02ah	; 77e2  .00.8T.8.......*
	defb 00dh,01ch,028h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0aah,055h	; 77f2  ..(............U
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h,000h,000h,000h,000h,000h,000h,000h,000h	; 7802  .U.U.U.U........
	defb 000h,000h,000h,000h,028h,000h,095h,020h,005h,0a2h,000h,000h,0c3h,0ffh,0fbh,0fbh	; 7812  ....(.. ........
	defb 000h,0dfh,0dfh,0dfh,0dfh,000h,000h,000h,000h,000h,000h,028h,082h,049h,092h,000h	; 7822  ...........(.I..
	defb 0a9h,044h,091h,0c3h,0ffh,0dfh,0dfh,0dfh,0dfh,000h,000h,000h,000h,000h,000h,000h	; 7832  .D..............
	defb 000h,014h,0a1h,000h,089h,004h,0a1h,044h,081h,0c3h,0ffh,0dfh,0dfh,000h,000h,000h	; 7842  .......D........
	defb 041h,024h,000h,055h,080h,0c3h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7852  A$.U............
	defb 000h,000h,000h,000h,000h,07ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7862  .....|..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7872  ................
	defb 07eh,042h,042h,042h,072h,072h,072h,07eh,000h,000h,004h,004h,004h,004h,00ch,00ch	; 7882  ~BBBrrr~........
	defb 00ch,00ch,000h,000h,07eh,062h,062h,002h,03eh,060h,060h,07eh,000h,000h,07eh,066h	; 7892  ....~bb.>``~..~f
	defb 006h,01ch,006h,006h,066h,07eh,000h,000h,01eh,022h,042h,042h,07fh,006h,006h,006h	; 78a2  ....f~..."BB....
	defb 000h,000h,07ch,060h,060h,07eh,002h,002h,062h,07eh,000h,000h,07eh,046h,040h,07eh	; 78b2  ..|``~..b~..~F@~
	defb 062h,066h,066h,07eh,000h,000h,07eh,002h,002h,002h,006h,006h,006h,006h,000h,000h	; 78c2  bff~..~.........
	defb 07ch,044h,044h,03ch,066h,066h,066h,07eh,000h,000h,07eh,042h,042h,046h,07eh,006h	; 78d2  |DD<fff~..~BBF~.
	defb 006h,006h,000h,000h,000h,010h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; 78e2  ................
	defb 008h,004h,0feh,004h,008h,000h,000h,000h,000h,000h,010h,020h,07fh,020h,010h,000h	; 78f2  ........... . ..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,018h,00ch,006h	; 7902  ............0...
	defb 006h,00ch,018h,030h,000h,000h,03ch,062h,062h,00ch,018h,018h,000h,018h,000h,000h	; 7912  ...0..<bb.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ch,022h,022h,03eh,062h,062h	; 7922  ..........."">bb
	defb 062h,062h,000h,000h,078h,044h,044h,07ch,046h,066h,066h,07eh,000h,000h,07eh,042h	; 7932  bb..xDD|Fff~..~B
	defb 040h,040h,040h,070h,072h,07eh,000h,000h,07ch,046h,046h,046h,066h,066h,066h,07ch	; 7942  @@@pr~..|FFFfff|
	defb 000h,000h,07eh,070h,070h,070h,07ch,060h,060h,07eh,000h,000h,07eh,070h,070h,070h	; 7952  ..~ppp|``~..~ppp
	defb 07ch,060h,060h,060h,000h,000h,07ch,044h,040h,04eh,046h,076h,076h,07eh,000h,000h	; 7962  |```..|D@NFvv~..
	defb 042h,042h,042h,07eh,042h,062h,062h,062h,000h,000h,010h,010h,010h,010h,018h,018h	; 7972  BBB~Bbbb........
	defb 018h,018h,000h,000h,004h,004h,004h,004h,00ch,04ch,04ch,07ch,000h,000h,044h,044h	; 7982  .........LL|..DD
	defb 048h,070h,078h,064h,062h,062h,000h,000h,040h,040h,040h,040h,060h,060h,060h,07eh	; 7992  Hpxdbb..@@@@```~
	defb 000h,000h,066h,076h,07eh,066h,066h,066h,066h,066h,000h,000h,066h,066h,076h,07eh	; 79a2  ..fv~fffff..ffv~
	defb 07eh,06eh,066h,066h,000h,000h,07eh,04eh,04eh,04eh,042h,042h,042h,07eh,000h,000h	; 79b2  ~nff..~NNNBBB~..
	defb 07eh,042h,042h,062h,07eh,060h,060h,060h,000h,000h,07eh,046h,046h,046h,04eh,04eh	; 79c2  ~BBb~```..~FFFNN
	defb 07eh,006h,000h,000h,07eh,066h,066h,066h,07eh,078h,066h,066h,000h,000h,07eh,066h	; 79d2  ~...~fff~xff..~f
	defb 060h,07eh,00eh,00eh,06eh,07eh,000h,000h,07eh,010h,010h,010h,018h,018h,018h,018h	; 79e2  `~..n~..~.......
	defb 000h,000h,072h,072h,072h,072h,072h,072h,07eh,07eh,000h,000h,072h,072h,072h,072h	; 79f2  ..rrrrrr~~..rrrr
	defb 07eh,07eh,03ch,030h,000h,000h,042h,042h,05ah,05ah,05ah,07eh,076h,022h,000h,000h	; 7a02  ~~<0..BBZZZ~v"..
	defb 062h,062h,062h,03ch,07eh,046h,046h,046h,000h,000h,062h,062h,062h,03ch,018h,018h	; 7a12  bbb<~FFF..bbb<..
	defb 018h,018h,000h,000h,07eh,002h,012h,03ch,068h,060h,060h,07eh,000h,000h,008h,010h	; 7a22  ....~..<h``~....
	defb 020h,020h,020h,020h,010h,008h,000h,000h,018h,018h,018h,018h,018h,018h,018h,018h	; 7a32      ............
	defb 018h,000h,010h,008h,004h,004h,004h,004h,008h,010h,000h,000h,038h,020h,020h,020h	; 7a42  ............8   
	defb 020h,020h,020h,038h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a52     8............
	defb 0ffh,000h,000h,01ch,022h,040h,04eh,042h,022h,01ch,0ffh,000h,000h,018h,024h,042h	; 7a62  ...."@NB".....$B
	defb 07eh,042h,042h,042h,0ffh,000h,000h,042h,066h,05ah,05ah,042h,042h,042h,0ffh,000h	; 7a72  ~BBB...BfZZBBB..
	defb 000h,07eh,040h,040h,078h,040h,040h,07eh,0ffh,000h,000h,006h,009h,010h,010h,010h	; 7a82  .~@@x@@~........
	defb 009h,006h,0ffh,000h,000h,010h,010h,090h,090h,090h,009h,006h,0ffh,000h,000h,09fh	; 7a92  ................
	defb 090h,090h,09eh,090h,010h,01fh,0ffh,000h,000h,0bch,022h,022h,03ch,028h,024h,0a2h	; 7aa2  ..........""<($.
	defb 0ffh,000h,000h,01ch,022h,042h,04eh,040h,022h,01ch,0ffh,000h,000h,042h,042h,042h	; 7ab2  ...."BN@"....BBB
	defb 07eh,042h,024h,018h,0ffh,000h,000h,042h,042h,042h,05ah,05ah,066h,042h,0ffh,000h	; 7ac2  ~B$....BBBZZfB..
	defb 000h,07eh,040h,040h,078h,040h,040h,07eh,0ffh,000h,000h,006h,009h,010h,010h,010h	; 7ad2  .~@@x@@~........
	defb 009h,006h,0ffh,000h,000h,006h,009h,090h,090h,090h,010h,010h,0ffh,000h,000h,01fh	; 7ae2  ................
	defb 010h,090h,09eh,090h,090h,09fh,0ffh,000h,000h,0a2h,024h,028h,03ch,022h,022h,0bch	; 7af2  ..........$(<"".
	defb 000h,000h,0ffh,000h,03eh,040h,04eh,042h,03eh,000h,000h,000h,0ffh,000h,03ch,042h	; 7b02  ....>@NB>.....<B
	defb 07eh,042h,042h,000h,000h,000h,0ffh,000h,066h,05ah,05ah,042h,042h,000h,000h,000h	; 7b12  ~BB.....fZZBB...
	defb 0ffh,000h,07ch,040h,078h,040h,07ch,000h,000h,000h,0ffh,000h,00fh,010h,010h,010h	; 7b22  ..|@x@|.........
	defb 00fh,000h,000h,000h,0ffh,000h,010h,090h,090h,090h,00fh,000h,000h,000h,0ffh,000h	; 7b32  ................
	defb 09fh,090h,09eh,090h,01fh,000h,000h,000h,0ffh,000h,0bch,022h,03ch,028h,0a4h,000h	; 7b42  ..........."<(..
	defb 000h,000h,0ffh,000h,03eh,042h,04eh,040h,03eh,000h,000h,000h,0ffh,000h,042h,042h	; 7b52  ....>BN@>.....BB
	defb 07eh,042h,03ch,000h,000h,000h,0ffh,000h,042h,042h,05ah,05ah,066h,000h,000h,000h	; 7b62  ~B<.....BBZZf...
	defb 0ffh,000h,07ch,040h,078h,040h,07ch,000h,000h,000h,0ffh,000h,00fh,010h,010h,010h	; 7b72  ..|@x@|.........
	defb 00fh,000h,000h,000h,0ffh,000h,00fh,090h,090h,090h,010h,000h,000h,000h,0ffh,000h	; 7b82  ................
	defb 01fh,090h,09eh,090h,09fh,000h,000h,000h,0ffh,000h,0a4h,028h,03ch,022h,0bch,000h	; 7b92  ...........(<"..
	defb 000h,000h,000h,000h,0ffh,000h,04eh,000h,0ffh,000h,000h,000h,000h,000h,0ffh,000h	; 7ba2  ......N.........
	defb 07eh,000h,0ffh,000h,000h,000h,000h,000h,0ffh,000h,05ah,000h,0ffh,000h,000h,000h	; 7bb2  ~.........Z.....
	defb 000h,000h,0ffh,000h,078h,000h,0ffh,000h,000h,000h,000h,000h,0ffh,000h,01fh,000h	; 7bc2  ....x...........
	defb 0ffh,000h,000h,000h,000h,000h,0ffh,000h,09fh,000h,0ffh,000h,000h,000h,000h,000h	; 7bd2  ................
	defb 0ffh,000h,09fh,000h,0ffh,000h,000h,000h,000h,000h,0ffh,000h,03eh,000h,0ffh,000h	; 7be2  ............>...
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,001h,001h,001h,001h,001h,001h	; 7bf2  ................
	defb 001h,001h,001h,001h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,001h,001h	; 7c02  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h,080h,080h	; 7c12  ................
	defb 080h,080h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h,000h,000h,000h,000h	; 7c22  ................
	defb 080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,000h	; 7c32  ................
	defb 000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h	; 7c42  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h	; 7c52  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c62  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c72  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c82  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c92  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ca2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cb2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cc2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cd2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,07fh,0ffh,03fh,03fh,03fh,07fh	; 7ce2  ............???.
	defb 07fh,07fh,0ffh,0ffh,0c0h,0e0h,0e0h,0e0h,0e0h,0e0h,0c0h,0c0h,0c0h,080h,007h,00fh	; 7cf2  ................
	defb 003h,003h,007h,007h,007h,007h,00fh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f3h	; 7d02  ................
	defb 0f1h,0e1h,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,000h,000h,000h,000h	; 7d12  ................
	defb 000h,000h,000h,000h,003h,007h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,0feh	; 7d22  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0feh,07fh,000h,000h,000h,000h,000h,000h	; 7d32  ................
	defb 000h,000h,003h,007h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,0fdh,000h,000h	; 7d42  ................
	defb 000h,000h,000h,000h,000h,000h,0feh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; 7d52  ................
	defb 001h,003h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h	; 7d62  ................
	defb 000h,000h,000h,000h,0fch,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d72  ................
	defb 000h,001h,001h,001h,003h,003h,007h,007h,00fh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7d82  ................
	defb 0fch,0fch,0fch,0f8h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh	; 7d92  ................
	defb 01fh,01fh,01fh,01fh,03fh,03fh,03fh,03fh,0e3h,0e7h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7da2  ....????........
	defb 0bfh,09fh,0feh,0fch,0fch,0f8h,0f0h,0e0h,0c0h,0c0h,0c0h,0e0h,001h,001h,001h,003h	; 7db2  ................
	defb 003h,003h,007h,007h,007h,007h,0feh,0feh,0fch,0fch,0f8h,0f9h,0f9h,0f1h,0f3h,0f3h	; 7dc2  ................
	defb 07fh,07fh,07fh,0feh,0feh,0feh,0feh,0fch,0fch,0fch,001h,001h,001h,001h,003h,003h	; 7dd2  ................
	defb 003h,007h,007h,007h,0fdh,0ffh,0ffh,0ffh,0ffh,0fch,0fch,0f9h,0f9h,0f9h,0ffh,0ffh	; 7de2  ................
	defb 0ffh,0ffh,0feh,0feh,0feh,0feh,0fch,0fch,003h,007h,007h,007h,00fh,00fh,00fh,00fh	; 7df2  ................
	defb 01fh,01fh,0ffh,0ffh,0ffh,0ffh,0f1h,0f1h,0f1h,0e3h,0e3h,0e3h,0feh,0feh,0feh,0feh	; 7e02  ................
	defb 0feh,0fch,0fch,0fch,0fch,0f8h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e12  ................
	defb 00fh,00fh,01fh,01fh,01fh,01fh,01fh,00fh,00fh,007h,0f8h,0f8h,0f8h,0ffh,0ffh,0ffh	; 7e22  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,004h,01ch,0fch,0fch,0f8h,0f8h,0f0h,0f0h,0e0h,07fh,07fh	; 7e32  ................
	defb 07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,09fh,09fh,09fh,00fh,00fh,00fh,007h,007h	; 7e42  ................
	defb 087h,003h,0e0h,0f0h,0f2h,0fah,0feh,0feh,0fch,0fch,0f8h,0f8h,00fh,00fh,00fh,00fh	; 7e52  ................
	defb 01fh,01fh,01fh,01fh,01fh,00fh,0f3h,0e7h,0e7h,0ffh,0ffh,0ffh,0ffh,0f7h,0e7h,0e7h	; 7e62  ................
	defb 0fch,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0f0h,0fch,0f8h,007h,00fh,00fh,00fh,00fh,01fh	; 7e72  ................
	defb 01fh,01fh,01fh,00fh,0f1h,0f3h,0f3h,0f3h,0e7h,0c7h,0c7h,0c7h,0c7h,0e3h,0fch,0f8h	; 7e82  ................
	defb 0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0fch,0f8h,01fh,01fh,03fh,03fh,03fh,03fh,03fh,01fh	; 7e92  ..........?????.
	defb 01fh,00fh,0c7h,0c7h,0c7h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0f8h,0f8h,0f0h	; 7ea2  ................
	defb 0f0h,0f0h,0f0h,0e0h,0e0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7eb2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,001h,003h,000h,000h,000h,000h	; 7ec2  ................
	defb 000h,001h,0ffh,0ffh,0feh,0ffh,07fh,0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,000h,000h	; 7ed2  ................
	defb 000h,000h,000h,000h,000h,000h,001h,003h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ee2  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,0fch,0feh,000h,000h,000h,000h	; 7ef2  ................
	defb 000h,000h,000h,000h,01fh,03fh,000h,000h,000h,000h,000h,000h,000h,000h,0e3h,0f7h	; 7f02  .....?..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,000h,000h,000h,000h,000h,000h	; 7f12  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h	; 7f22  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,007h,007h,007h,000h,000h,000h,001h	; 7f32  ................
	defb 001h,001h,0ffh,0ffh,0ffh,0ffh,0f8h,0f8h,0f8h,0f1h,0f1h,0f1h,0ffh,0ffh,0ffh,0ffh	; 7f42  ................
	defb 0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f52  ................
	defb 003h,007h,007h,007h,00fh,00fh,00fh,00fh,01fh,01fh,0ffh,0ffh,0ffh,0ffh,0f1h,0f1h	; 7f62  ................
	defb 0f1h,0e3h,0e3h,0e3h,0feh,0fch,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f8h,0f8h,003h,007h	; 7f72  ................
	defb 007h,007h,00fh,00fh,00fh,00fh,01fh,01fh,0ffh,0ffh,0ffh,0ffh,0f0h,0f1h,0e1h,0ffh	; 7f82  ................
	defb 0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,0fch,0fch,0fch,0fch,0f8h,00fh,00fh,00fh,01fh	; 7f92  ................
	defb 01fh,01fh,03fh,03fh,03fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,0e0h,0c0h,0c0h,0c0h	; 7fa2  ..????..........
	defb 0f0h,0e0h,0e0h,0e0h,0c0h,000h,000h,000h,000h,000h,004h,002h,001h,001h,000h,010h	; 7fb2  ................
	defb 092h,054h,038h,038h,090h,0a0h,0c0h,0c0h,000h,008h,049h,02ah,01ch,01ch,000h,000h	; 7fc2  .T88......I*....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,003h,003h,007h,007h,007h,007h	; 7fd2  ................
	defb 00fh,00fh,0e3h,0e3h,0e3h,0e3h,0c7h,0c7h,0c7h,0c7h,08fh,08fh,0e0h,0e0h,0e0h,0e0h	; 7fe2  ................
	defb 0c0h,0c0h,0c0h,0c0h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ff2  ................
	defb 01fh,01fh,03fh,03fh,03fh,03fh,03fh,01fh,01fh,00fh,0c7h,0c7h,0c7h,0ffh,0ffh,0ffh	; 8002  ..?????.........
	defb 0ffh,0ffh,0ffh,0ffh,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0feh,0fch,0f8h,0f8h,01fh,01fh	; 8012  ................
	defb 03fh,03fh,03fh,03fh,03fh,01fh,01fh,00fh,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 8022  ?????...........
	defb 0ffh,0ffh,000h,000h,008h,018h,0f8h,0f0h,0f0h,0e0h,0e0h,0c0h,07fh,07fh,07fh,07fh	; 8032  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h,080h,080h,080h,000h,000h,000h,000h,080h,000h	; 8042  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8052  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8062  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh,01fh,01fh,01fh,01fh,0ffh,0ffh	; 8072  ................
	defb 0ffh,0ffh,01fh,01fh,01fh,01fh,01fh,01fh,0ffh,0ffh,0ffh,0ffh,080h,080h,000h,000h	; 8082  ................
	defb 000h,000h,0e0h,0e0h,0e0h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8092  ................

; ----------------------------------------------------------------------
; DATOS colores: Los colores de cada dibujo, con la misma cuenta. Los que
;   sobran, a rayas de 39 y 00
;   0x80a2..0x8e00  (3422 bytes)
DATA_colores:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,05fh,05fh,00fh,00fh,00fh	; 80a2  ..........___...
	defb 00fh,05fh,05fh,050h,050h,050h,050h,050h,0f0h,050h,050h,050h,050h,050h,050h,050h	; 80b2  .__PPPPP.PPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80c2  PPPPPPPP........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80d2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,060h,0f0h,0f0h	; 80e2  ...........`.`..
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80f2  ``````````......
	defb 0f0h,0f0h,0f0h,0f0h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8102  ....PPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,060h,060h,060h,060h,060h,060h,060h,060h	; 8112  PPPPPPPP````````
	defb 060h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,060h,060h,060h	; 8122  ``..........````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8132  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8142  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8152  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8162  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8172  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8182  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8192  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 81a2  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 81b2  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 81c2  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 81d2  ````````````````
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 81e2  ................
	defb 0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h,0b0h	; 81f2  ................
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,000h,000h,000h,000h,000h,000h,000h,000h	; 8202  ................
	defb 000h,000h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,060h,060h,050h,050h	; 8212  ............``PP
	defb 050h,050h,050h,050h,050h,050h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8222  PPPPPP..........
	defb 0a0h,0a0h,0a0h,060h,060h,050h,050h,050h,050h,050h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8232  ...``PPPPP......
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,060h,060h,050h,050h,050h,0a0h,0a0h	; 8242  .........``PPP..
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,060h,060h,050h,000h,000h,000h,000h,000h,000h,000h,000h	; 8252  .....``P........
	defb 000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h	; 8262  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8272  ................
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8282  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8292  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 82a2  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 82b2  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 82c2  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 82d2  ````````````````
	defb 060h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 82e2  ````............
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 82f2  ................
	defb 0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h	; 8302  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8312  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,050h,050h,050h,050h,050h	; 8322  ..........PPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8332  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8342  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8352  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8362  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8372  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8382  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8392  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 83a2  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 83b2  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 83c2  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 83d2  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 83e2  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 83f2  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8402  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 8412  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,0f0h,0f0h	; 8422  PPPPPPPPPPPPPP..
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8432  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8442  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8452  ................
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8462  `.........`.....
	defb 0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h	; 8472  ....`.........`.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8482  ........`.......
	defb 0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h	; 8492  ..`.........`...
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 84a2  ......`.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h	; 84b2  `.........`.....
	defb 0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h	; 84c2  ....`.........`.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 84d2  ........`.......
	defb 0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h	; 84e2  ..`.........`...
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 84f2  ......`.........
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h	; 8502  ```.......```...
	defb 0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h	; 8512  ....```.......``
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8522  `.......```.....
	defb 0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h	; 8532  ..```.......```.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8542  ......```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h	; 8552  ```.......```...
	defb 0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h	; 8562  ....```.......``
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8572  `.......```.....
	defb 0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h	; 8582  ..```.......```.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8592  ......```.......
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,0f0h	; 85a2  `````...```````.
	defb 0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h,060h,060h	; 85b2  ..```````...````
	defb 060h,060h,060h,0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,0f0h,0f0h,0f0h	; 85c2  ```...```````...
	defb 060h,060h,060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h	; 85d2  ```````...``````
	defb 060h,0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 85e2  `...```````...``
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 85f2  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8602  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8612  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8622  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8632  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8642  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,000h,000h	; 8652  ``````````````..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8662  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8672  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8682  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8692  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86a2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86b2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86c2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86d2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 86e2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 86f2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8702  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8712  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8722  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8732  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8742  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8752  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8762  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8772  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8782  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8792  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 87a2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 87b2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 87c2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 87d2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 87e2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 87f2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8802  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8812  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8822  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8832  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8842  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8852  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8862  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8872  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8882  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8892  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88a2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88b2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88c2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88d2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88e2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88f2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8902  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8912  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8922  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,080h,080h,080h,080h,080h,080h,080h,080h	; 8932  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 8942  ................
	defb 080h,080h,080h,080h,080h,080h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8952  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8962  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8972  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8982  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8992  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 89a2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 89b2  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 89c2  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,080h,080h,080h,080h,080h,080h,080h,080h	; 89d2  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 89e2  ................
	defb 080h,080h,080h,080h,080h,080h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 89f2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a02  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a12  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a22  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a32  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a42  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a52  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a62  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,080h,080h,080h,080h,080h,080h,080h,080h	; 8a72  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 8a82  ................
	defb 080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a92  ................
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8aa2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8ab2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8ac2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8ad2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8ae2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8af2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b02  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b12  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b22  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b32  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b42  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b52  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b62  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b72  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b82  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8b92  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8ba2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8bb2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8bc2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8bd2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8be2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8bf2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c02  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c12  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c22  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c32  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c42  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c52  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c62  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c72  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c82  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8c92  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8ca2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8cb2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8cc2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8cd2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8ce2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8cf2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d02  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d12  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d22  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d32  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d42  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d52  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d62  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d72  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d82  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8d92  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8da2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8db2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8dc2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8dd2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8de2  9.9.9.9.9.9.9.9.
	defb 039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h,039h,000h	; 8df2  9.9.9.9.9.9.9.

; ----------------------------------------------------------------------
; DATOS niveles: Los 50 niveles: 256 bytes cada uno, 16 filas de 32 casillas,
;   dos por byte, la mitad baja primero
;   0x8e00..0xc000  (12800 bytes)
DATA_niveles:
	defb 000h,033h,033h,033h,033h,033h,033h,033h,003h,060h,030h,033h,033h,033h,033h,000h	; 8e00  .3333333.`03333.
	defb 000h,000h,058h,000h,000h,000h,045h,044h,000h,060h,050h,000h,000h,000h,007h,000h	; 8e10  ..X...ED.`P.....
	defb 000h,033h,063h,022h,033h,033h,023h,021h,033h,060h,050h,033h,033h,050h,023h,000h	; 8e20  .3c"33#!3`P33P#.
	defb 000h,043h,054h,000h,000h,000h,050h,044h,044h,005h,050h,000h,020h,022h,022h,000h	; 8e30  .CT...PDD.P. "".
	defb 000h,003h,050h,000h,000h,000h,070h,020h,027h,085h,050h,000h,007h,000h,022h,000h	; 8e40  ..P...p '.P...".
	defb 000h,007h,051h,000h,000h,000h,050h,000h,000h,023h,005h,033h,022h,022h,023h,000h	; 8e50  ..Q...P..#.3""#.
	defb 000h,023h,051h,044h,044h,044h,054h,044h,044h,034h,045h,044h,044h,044h,035h,000h	; 8e60  .#QDDDTDD4EDDD5.
	defb 000h,072h,030h,000h,000h,000h,050h,000h,070h,035h,033h,000h,000h,000h,025h,000h	; 8e70  .r0...P.p53...%.
	defb 000h,033h,021h,000h,000h,077h,057h,000h,000h,035h,044h,044h,000h,070h,055h,000h	; 8e80  .3!..wW..5DD.pU.
	defb 000h,003h,000h,000h,000h,000h,050h,000h,000h,035h,005h,007h,000h,010h,053h,000h	; 8e90  ......P..5....S.
	defb 000h,022h,012h,022h,000h,000h,050h,090h,000h,035h,005h,000h,000h,000h,050h,000h	; 8ea0  ."."..P..5....P.
	defb 000h,052h,044h,044h,050h,023h,022h,023h,012h,033h,005h,000h,000h,000h,050h,000h	; 8eb0  .RDDP#"#.3....P.
	defb 000h,052h,007h,000h,052h,000h,000h,000h,000h,025h,005h,030h,022h,022h,050h,000h	; 8ec0  .R..R....%.0""P.
	defb 000h,052h,043h,024h,022h,005h,000h,000h,000h,035h,005h,020h,070h,030h,050h,000h	; 8ed0  .RC$"....5. p0P.
	defb 000h,052h,000h,022h,032h,052h,000h,008h,000h,005h,005h,000h,032h,023h,033h,000h	; 8ee0  .R."2R......2#3.
	defb 000h,023h,022h,022h,033h,033h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 8ef0  .#""33""""""""".
	defb 000h,000h,000h,000h,000h,000h,007h,000h,000h,000h,000h,000h,000h,060h,000h,000h	; 8f00  .............`..
	defb 000h,000h,000h,000h,000h,025h,022h,022h,022h,000h,007h,000h,000h,060h,000h,000h	; 8f10  .....%"""....`..
	defb 000h,000h,000h,007h,000h,005h,000h,000h,020h,022h,022h,002h,000h,060h,000h,000h	; 8f20  ........ ""..`..
	defb 000h,022h,022h,022h,022h,022h,005h,000h,000h,000h,000h,000h,000h,060h,000h,000h	; 8f30  .""""".......`..
	defb 000h,000h,000h,000h,000h,000h,025h,022h,022h,062h,022h,022h,052h,022h,000h,000h	; 8f40  ......%""b""R"..
	defb 000h,008h,000h,000h,000h,000h,005h,000h,000h,060h,000h,000h,050h,000h,000h,000h	; 8f50  .........`..P...
	defb 000h,022h,022h,022h,022h,022h,005h,000h,000h,060h,080h,000h,050h,000h,070h,000h	; 8f60  ."""""...`..P.p.
	defb 000h,022h,022h,022h,022h,022h,025h,022h,022h,022h,033h,000h,050h,022h,022h,000h	; 8f70  ."""""%"""3.P"".
	defb 000h,022h,022h,022h,022h,022h,005h,000h,000h,000h,000h,000h,050h,000h,000h,000h	; 8f80  ."""""......P...
	defb 000h,022h,022h,022h,022h,022h,005h,000h,000h,000h,007h,044h,054h,000h,000h,000h	; 8f90  .""""".....DT...
	defb 000h,022h,000h,000h,000h,022h,005h,000h,000h,000h,022h,000h,050h,000h,000h,000h	; 8fa0  ."..."....".P...
	defb 000h,022h,000h,077h,000h,022h,005h,000h,000h,007h,000h,000h,050h,000h,000h,000h	; 8fb0  .".w."......P...
	defb 000h,022h,022h,022h,022h,022h,052h,022h,022h,022h,052h,000h,050h,000h,000h,000h	; 8fc0  ."""""R"""R.P...
	defb 000h,000h,000h,000h,000h,000h,050h,000h,000h,000h,020h,022h,022h,022h,052h,000h	; 8fd0  ......P... """R.
	defb 000h,000h,000h,007h,000h,090h,050h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; 8fe0  ......P.......P.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 8ff0  ."""""""""""""".
	defb 000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,080h,000h,000h,000h	; 9000  ................
	defb 000h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,061h,000h	; 9010  .QQQQQQQQQQQQQa.
	defb 000h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,061h,000h	; 9020  .QQQQQQQQQQQQQa.
	defb 000h,057h,052h,050h,052h,057h,052h,050h,052h,057h,052h,050h,052h,057h,062h,000h	; 9030  .WRPRWRPRWRPRWb.
	defb 000h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,062h,000h	; 9040  .QRQRQRQRQRQRQb.
	defb 000h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,062h,000h	; 9050  .QRQRQRQRQRQRQb.
	defb 000h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,062h,000h	; 9060  .QRQRQRQRQRQRQb.
	defb 000h,050h,052h,057h,052h,050h,052h,057h,052h,050h,052h,057h,052h,050h,062h,000h	; 9070  .PRWRPRWRPRWRPb.
	defb 000h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,062h,000h	; 9080  .QRQRQRQRQRQRQb.
	defb 000h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,062h,000h	; 9090  .QRQRQRQRQRQRQb.
	defb 000h,057h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,060h,000h	; 90a0  .WPPPPPPPPPPPP`.
	defb 000h,025h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,062h,000h	; 90b0  .%""""""""""""b.
	defb 000h,005h,000h,000h,000h,000h,007h,008h,007h,000h,007h,008h,000h,000h,060h,000h	; 90c0  ..............`.
	defb 000h,035h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,063h,000h	; 90d0  .5333333333333c.
	defb 000h,075h,000h,000h,000h,090h,000h,000h,000h,000h,000h,000h,000h,000h,067h,000h	; 90e0  .u............g.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 90f0  ."""""""""""""".
	defb 000h,022h,022h,002h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 9100  ."".""""""""""".
	defb 000h,000h,000h,062h,002h,044h,044h,044h,004h,000h,000h,000h,000h,000h,020h,000h	; 9110  ...b.DDD...... .
	defb 000h,026h,062h,060h,002h,072h,000h,020h,025h,000h,000h,000h,000h,080h,020h,000h	; 9120  .&b`.r. %..... .
	defb 000h,006h,022h,022h,002h,022h,022h,022h,025h,022h,022h,007h,052h,022h,022h,000h	; 9130  ..""."""%"".R"".
	defb 000h,062h,000h,000h,047h,044h,022h,022h,025h,022h,022h,022h,052h,002h,022h,000h	; 9140  .b..GD""%"""R.".
	defb 000h,022h,022h,022h,002h,000h,002h,020h,025h,022h,020h,022h,052h,002h,022h,000h	; 9150  ."""... %" "R.".
	defb 000h,000h,000h,000h,080h,000h,000h,020h,025h,022h,020h,002h,052h,072h,020h,000h	; 9160  ....... %" .Rr .
	defb 000h,025h,022h,022h,022h,025h,075h,020h,025h,022h,020h,002h,052h,022h,022h,000h	; 9170  .%"""%u %" .R"".
	defb 000h,005h,000h,000h,000h,025h,022h,022h,025h,022h,007h,002h,052h,022h,020h,000h	; 9180  .....%""%"..R" .
	defb 000h,005h,000h,000h,000h,000h,022h,022h,025h,022h,022h,002h,052h,022h,027h,000h	; 9190  ......""%"".R"'.
	defb 000h,005h,000h,000h,000h,002h,000h,000h,005h,000h,000h,000h,050h,000h,020h,000h	; 91a0  ............P. .
	defb 000h,025h,022h,025h,022h,052h,032h,032h,032h,032h,032h,032h,052h,032h,032h,000h	; 91b0  .%"%"R222222R22.
	defb 000h,025h,022h,025h,022h,052h,022h,022h,022h,000h,022h,022h,052h,032h,032h,000h	; 91c0  .%"%"R""".""R22.
	defb 000h,005h,000h,005h,000h,050h,000h,020h,022h,002h,020h,022h,052h,000h,000h,000h	; 91d0  .....P. ". "R...
	defb 000h,025h,022h,022h,022h,052h,022h,022h,022h,022h,007h,022h,022h,022h,052h,000h	; 91e0  .%"""R""""."""R.
	defb 000h,095h,000h,000h,000h,050h,070h,020h,022h,022h,002h,080h,000h,000h,050h,000h	; 91f0  .....Pp ""....P.
	defb 000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,000h	; 9200  ..............`.
	defb 000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,000h	; 9210  ..............`.
	defb 000h,022h,022h,022h,025h,022h,052h,008h,058h,022h,022h,025h,022h,022h,022h,000h	; 9220  ."""%"R.X""%""".
	defb 000h,040h,000h,000h,005h,000h,050h,053h,053h,000h,000h,005h,000h,000h,004h,000h	; 9230  .@....PSS.......
	defb 000h,005h,022h,022h,002h,000h,000h,050h,000h,070h,000h,022h,022h,022h,050h,000h	; 9240  ..""...P.p."""P.
	defb 000h,005h,022h,022h,002h,020h,055h,055h,055h,025h,000h,022h,022h,022h,050h,000h	; 9250  .."". UUU%."""P.
	defb 000h,005h,022h,072h,002h,020h,035h,033h,033h,025h,000h,022h,027h,022h,050h,000h	; 9260  .."r. 533%."'"P.
	defb 000h,005h,022h,022h,002h,020h,055h,055h,055h,025h,000h,022h,022h,022h,050h,000h	; 9270  .."". UUU%."""P.
	defb 000h,005h,000h,000h,000h,000h,044h,044h,044h,004h,000h,000h,000h,000h,050h,000h	; 9280  ......DDD.....P.
	defb 000h,005h,008h,000h,005h,000h,000h,030h,000h,000h,000h,005h,000h,080h,050h,000h	; 9290  .......0......P.
	defb 000h,035h,033h,033h,005h,000h,070h,033h,073h,000h,000h,035h,033h,033h,053h,000h	; 92a0  .533..p3s..533S.
	defb 000h,005h,000h,000h,005h,000h,030h,033h,033h,000h,000h,005h,000h,000h,050h,000h	; 92b0  ......033.....P.
	defb 000h,025h,022h,022h,005h,000h,033h,033h,033h,003h,000h,025h,022h,022h,052h,000h	; 92c0  .%""..333..%""R.
	defb 000h,005h,000h,000h,005h,037h,033h,033h,033h,033h,007h,005h,000h,000h,050h,000h	; 92d0  .....73333....P.
	defb 000h,035h,033h,033h,005h,033h,033h,033h,033h,033h,003h,035h,033h,033h,053h,000h	; 92e0  .533.33333.533S.
	defb 000h,007h,000h,000h,035h,033h,033h,033h,033h,033h,033h,005h,090h,000h,070h,000h	; 92f0  ....5333333...p.
	defb 000h,003h,000h,000h,000h,000h,000h,000h,000h,033h,033h,033h,033h,033h,063h,000h	; 9300  .........33333c.
	defb 000h,083h,000h,000h,000h,000h,008h,000h,000h,003h,070h,030h,000h,000h,060h,000h	; 9310  ..........p0..`.
	defb 000h,033h,044h,044h,044h,022h,022h,052h,090h,003h,035h,030h,035h,022h,062h,000h	; 9320  .3DDD""R..505"b.
	defb 000h,023h,022h,022h,000h,070h,000h,022h,032h,003h,035h,030h,035h,022h,062h,000h	; 9330  .#"".p."2.505"b.
	defb 000h,003h,000h,020h,022h,022h,002h,000h,000h,000h,035h,030h,035h,000h,060h,000h	; 9340  ... ""....505.`.
	defb 000h,022h,052h,000h,000h,000h,022h,022h,005h,007h,035h,030h,035h,070h,060h,000h	; 9350  ."R...""..505p`.
	defb 000h,002h,022h,032h,052h,000h,000h,000h,025h,022h,033h,030h,035h,022h,062h,000h	; 9360  .."2R...%"305"b.
	defb 000h,002h,070h,000h,022h,023h,005h,000h,005h,000h,030h,030h,035h,022h,062h,000h	; 9370  ..p."#....005"b.
	defb 000h,022h,022h,002h,000h,020h,022h,023h,005h,000h,030h,030h,035h,000h,060h,000h	; 9380  ."".. "#..005.`.
	defb 000h,002h,007h,032h,025h,000h,000h,020h,032h,022h,035h,030h,035h,077h,060h,000h	; 9390  ...2%.. 2"505w`.
	defb 000h,022h,002h,000h,025h,032h,023h,000h,007h,030h,035h,030h,035h,022h,062h,000h	; 93a0  ."..%2#..0505"b.
	defb 000h,002h,032h,022h,005h,000h,020h,022h,033h,032h,035h,030h,035h,022h,062h,000h	; 93b0  ..2".. "32505"b.
	defb 000h,002h,000h,022h,032h,022h,005h,070h,000h,030h,035h,030h,035h,020h,062h,000h	; 93c0  ..."2".p.0505 b.
	defb 000h,002h,025h,002h,000h,027h,022h,033h,052h,032h,035h,030h,035h,000h,062h,000h	; 93d0  ..%..'"3R2505.b.
	defb 000h,002h,025h,000h,000h,000h,000h,000h,050h,070h,035h,000h,005h,000h,067h,000h	; 93e0  ..%.....Pp5...g.
	defb 000h,072h,025h,023h,022h,032h,022h,022h,032h,022h,033h,022h,023h,022h,022h,000h	; 93f0  .r%#"2""2"3"#"".
	defb 000h,032h,032h,023h,000h,000h,000h,000h,000h,000h,060h,023h,033h,022h,032h,000h	; 9400  .22#......`#3"2.
	defb 000h,022h,033h,022h,000h,000h,000h,000h,000h,000h,060h,032h,023h,022h,033h,000h	; 9410  ."3"......`2#"3.
	defb 000h,000h,030h,032h,002h,070h,000h,000h,000h,007h,060h,032h,000h,000h,030h,000h	; 9420  ..02.p....`2..0.
	defb 000h,025h,000h,030h,022h,023h,022h,053h,022h,003h,060h,032h,020h,053h,030h,000h	; 9430  .%.0"#"S".`2 S0.
	defb 000h,025h,003h,030h,032h,023h,022h,053h,020h,002h,067h,003h,020h,053h,030h,000h	; 9440  .%.02#"S .g. S0.
	defb 000h,025h,002h,000h,000h,023h,032h,053h,000h,032h,022h,002h,027h,053h,030h,000h	; 9450  .%...#2S.2".'S0.
	defb 000h,035h,022h,007h,000h,020h,033h,052h,000h,000h,000h,000h,022h,053h,007h,000h	; 9460  .5".. 3R...."S..
	defb 000h,025h,023h,022h,002h,000h,023h,052h,000h,044h,044h,044h,024h,033h,052h,000h	; 9470  .%#"..#R.DDD$3R.
	defb 000h,005h,033h,032h,022h,007h,020h,053h,070h,000h,000h,000h,020h,003h,050h,000h	; 9480  ..32". Sp... .P.
	defb 000h,005h,000h,000h,025h,002h,000h,033h,032h,023h,003h,000h,020h,003h,050h,000h	; 9490  ....%..32#.. .P.
	defb 000h,023h,022h,033h,035h,022h,000h,000h,000h,000h,000h,000h,027h,003h,050h,000h	; 94a0  .#"35"......'.P.
	defb 000h,032h,032h,033h,025h,023h,072h,000h,080h,000h,000h,027h,022h,003h,050h,000h	; 94b0  .223%#r....'".P.
	defb 000h,000h,070h,000h,035h,023h,022h,031h,033h,033h,013h,022h,032h,053h,022h,000h	; 94c0  ..p.5#"133."2S".
	defb 000h,025h,023h,022h,033h,000h,080h,000h,000h,000h,000h,090h,000h,050h,023h,000h	; 94d0  .%#"3........P#.
	defb 000h,035h,022h,032h,000h,025h,032h,023h,033h,022h,023h,033h,022h,033h,023h,000h	; 94e0  .5"2.%2#3"#3"3#.
	defb 000h,005h,000h,007h,000h,005h,000h,000h,000h,000h,000h,080h,000h,030h,032h,000h	; 94f0  .............02.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,000h,000h,026h,000h	; 9500  .""""""""""...&.
	defb 000h,002h,029h,042h,044h,030h,003h,000h,007h,000h,000h,000h,000h,000h,026h,000h	; 9510  ..)BD0........&.
	defb 000h,002h,032h,000h,007h,035h,023h,022h,022h,052h,005h,025h,005h,005h,026h,000h	; 9520  ..2..5#""R.%..&.
	defb 000h,002h,002h,000h,000h,005h,000h,030h,023h,050h,075h,005h,005h,005h,026h,000h	; 9530  .......0#Pu...&.
	defb 000h,002h,052h,022h,022h,023h,072h,000h,020h,050h,005h,005h,025h,005h,026h,000h	; 9540  ..R""#r. P..%.&.
	defb 000h,002h,052h,002h,000h,000h,030h,022h,000h,050h,005h,005h,005h,005h,026h,000h	; 9550  ..R...0".P....&.
	defb 000h,072h,050h,002h,000h,007h,020h,023h,050h,002h,005h,005h,005h,005h,026h,000h	; 9560  .rP... #P.....&.
	defb 000h,022h,055h,022h,021h,023h,022h,023h,050h,072h,062h,022h,025h,005h,026h,000h	; 9570  ."U"!#"#Prb"%.&.
	defb 000h,022h,005h,000h,000h,080h,000h,000h,050h,012h,062h,002h,005h,005h,026h,000h	; 9580  ."......P.b...&.
	defb 000h,022h,025h,032h,022h,022h,022h,032h,055h,005h,062h,002h,005h,005h,026h,000h	; 9590  ."%2"""2U.b...&.
	defb 000h,022h,005h,032h,022h,022h,022h,032h,055h,000h,062h,002h,005h,085h,025h,000h	; 95a0  .".2"""2U.b...%.
	defb 000h,002h,005h,030h,000h,007h,000h,030h,005h,000h,062h,052h,025h,022h,025h,000h	; 95b0  ...0...0..bR%"%.
	defb 000h,002h,055h,032h,022h,022h,022h,032h,005h,007h,062h,052h,008h,000h,025h,000h	; 95c0  ..U2"""2..bR..%.
	defb 000h,002h,052h,032h,022h,022h,022h,032h,035h,033h,062h,022h,022h,000h,025h,000h	; 95d0  ..R2"""253b"".%.
	defb 000h,002h,052h,002h,000h,000h,007h,030h,023h,000h,060h,000h,020h,000h,025h,000h	; 95e0  ..R....0#.`. .%.
	defb 000h,002h,057h,020h,033h,033h,033h,033h,023h,080h,060h,000h,020h,022h,022h,000h	; 95f0  ..W 3333#.`. "".
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h	; 9600  ................
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,062h,000h	; 9610  ."""""""""""""b.
	defb 000h,007h,008h,000h,000h,002h,000h,000h,000h,007h,020h,070h,000h,000h,060h,000h	; 9620  .......... p..`.
	defb 000h,022h,052h,002h,052h,052h,022h,022h,022h,022h,020h,025h,020h,052h,022h,000h	; 9630  ."R.RR"""" % R".
	defb 000h,022h,052h,052h,052h,052h,002h,070h,000h,020h,020h,025h,020h,052h,022h,000h	; 9640  ."RRRR.p.  % R".
	defb 000h,022h,052h,052h,002h,052h,002h,022h,022h,020h,020h,025h,000h,050h,050h,000h	; 9650  ."RR.R.""  %.PP.
	defb 000h,072h,052h,052h,052h,052h,052h,092h,020h,020h,020h,025h,020h,022h,052h,000h	; 9660  .rRRRRR.   % "R.
	defb 000h,002h,050h,052h,052h,052h,052h,022h,020h,020h,020h,025h,020h,005h,050h,000h	; 9670  ..PRRRR"   % .P.
	defb 000h,050h,052h,052h,052h,052h,052h,000h,027h,020h,020h,025h,020h,025h,022h,000h	; 9680  .PRRRRR.'  % %".
	defb 000h,025h,022h,050h,052h,052h,022h,022h,022h,020h,020h,025h,020h,005h,000h,000h	; 9690  .%"PRR"""  % ...
	defb 000h,025h,002h,052h,052h,052h,070h,000h,000h,020h,020h,005h,024h,022h,052h,000h	; 96a0  .%.RRRp..  .$"R.
	defb 000h,005h,040h,052h,052h,022h,022h,022h,022h,022h,020h,025h,020h,005h,050h,000h	; 96b0  ..@RR""""" % .P.
	defb 000h,025h,002h,052h,052h,000h,000h,000h,000h,000h,020h,025h,020h,025h,022h,000h	; 96c0  .%.RR..... % %".
	defb 000h,044h,002h,052h,022h,022h,022h,022h,022h,022h,022h,025h,020h,005h,050h,000h	; 96d0  .D.R"""""""% .P.
	defb 000h,000h,000h,050h,000h,000h,000h,008h,000h,000h,000h,025h,020h,022h,052h,000h	; 96e0  ...P.......% "R.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,080h,000h,050h,000h	; 96f0  ."""""""""""..P.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,000h,000h	; 9700  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,000h,000h	; 9710  ................
	defb 000h,008h,000h,000h,000h,027h,007h,000h,000h,000h,000h,000h,026h,007h,000h,000h	; 9720  .....'......&...
	defb 000h,022h,022h,052h,022h,022h,022h,022h,025h,025h,022h,022h,022h,022h,052h,000h	; 9730  .""R""""%%""""R.
	defb 000h,007h,000h,052h,070h,000h,000h,000h,025h,005h,000h,020h,000h,000h,050h,000h	; 9740  ...Rp...%.. ..P.
	defb 000h,022h,052h,022h,022h,052h,022h,022h,022h,022h,022h,025h,025h,022h,022h,000h	; 9750  ."R""R"""""%%"".
	defb 000h,007h,050h,000h,000h,050h,000h,008h,000h,000h,000h,025h,005h,000h,070h,000h	; 9760  ..P..P.....%..p.
	defb 000h,052h,022h,022h,022h,022h,022h,022h,022h,025h,022h,022h,022h,022h,022h,000h	; 9770  .R"""""""%""""".
	defb 000h,057h,022h,007h,020h,000h,000h,000h,027h,005h,000h,000h,028h,007h,000h,000h	; 9780  .W". ...'...(...
	defb 000h,022h,022h,022h,022h,052h,022h,022h,022h,022h,052h,022h,022h,022h,022h,000h	; 9790  .""""R""""R"""".
	defb 000h,022h,005h,000h,000h,058h,022h,072h,020h,002h,050h,000h,022h,000h,027h,000h	; 97a0  ."...X"r .P.".'.
	defb 000h,022h,025h,022h,052h,022h,022h,022h,022h,052h,022h,052h,022h,022h,022h,000h	; 97b0  ."%"R""""R"R""".
	defb 000h,007h,025h,022h,052h,002h,027h,022h,022h,057h,022h,052h,000h,000h,022h,000h	; 97c0  ..%"R.'""W"R..".
	defb 000h,022h,025h,022h,052h,022h,022h,022h,022h,052h,022h,022h,022h,025h,022h,000h	; 97d0  ."%"R""""R"""%".
	defb 000h,022h,005h,000h,052h,000h,000h,020h,090h,050h,000h,002h,000h,005h,070h,000h	; 97e0  ."..R.. .P....p.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 97f0  ."""""""""""""".
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,070h,000h,000h,000h,000h,000h,000h	; 9800  .........p......
	defb 000h,000h,000h,000h,000h,070h,000h,022h,022h,022h,025h,070h,000h,000h,000h,000h	; 9810  .....p."""%p....
	defb 000h,000h,000h,020h,022h,021h,022h,002h,000h,000h,025h,022h,022h,021h,000h,000h	; 9820  ... "!"...%""!..
	defb 000h,000h,000h,020h,000h,000h,000h,002h,000h,000h,025h,000h,000h,020h,000h,000h	; 9830  ... ......%.. ..
	defb 000h,000h,000h,020h,080h,007h,000h,002h,000h,000h,025h,000h,000h,020h,000h,000h	; 9840  ... ......%.. ..
	defb 000h,020h,022h,022h,022h,002h,007h,072h,000h,052h,022h,022h,072h,027h,000h,000h	; 9850  . """..r.R""r'..
	defb 000h,020h,000h,000h,000h,022h,012h,022h,022h,052h,000h,000h,012h,022h,022h,000h	; 9860  . ...".""R..."".
	defb 000h,020h,000h,000h,000h,002h,000h,000h,007h,052h,080h,007h,000h,040h,020h,000h	; 9870  . .......R...@ .
	defb 000h,020h,000h,000h,000h,002h,000h,050h,022h,022h,022h,022h,022h,002h,025h,000h	; 9880  . .....P""""".%.
	defb 000h,020h,000h,070h,070h,002h,000h,050h,002h,000h,000h,000h,000h,007h,025h,000h	; 9890  . .pp..P......%.
	defb 000h,020h,000h,022h,022h,002h,000h,050h,002h,000h,050h,052h,050h,022h,022h,000h	; 98a0  . .""..P..PRP"".
	defb 000h,020h,022h,002h,000h,002h,027h,025h,022h,002h,050h,022h,012h,002h,000h,000h	; 98b0  . "...'%".P"....
	defb 000h,000h,000h,002h,007h,022h,022h,005h,000h,002h,057h,002h,000h,000h,000h,000h	; 98c0  .....""...W.....
	defb 000h,000h,000h,022h,022h,002h,020h,005h,000h,022h,012h,002h,000h,000h,000h,000h	; 98d0  ..."". .."......
	defb 000h,000h,000h,000h,000h,000h,000h,005h,000h,000h,090h,000h,000h,000h,000h,000h	; 98e0  ................
	defb 000h,023h,023h,023h,023h,023h,023h,023h,023h,023h,023h,023h,023h,023h,023h,000h	; 98f0  .##############.
	defb 000h,007h,000h,022h,022h,022h,022h,022h,062h,022h,022h,022h,022h,022h,022h,000h	; 9900  ..."""""b"""""".
	defb 000h,025h,044h,044h,000h,040h,000h,070h,062h,002h,000h,000h,000h,000h,020h,000h	; 9910  .%DD.@.pb..... .
	defb 000h,025h,027h,020h,022h,002h,022h,022h,062h,052h,022h,052h,022h,022h,025h,000h	; 9920  .%' ".""bR"R""%.
	defb 000h,025h,027h,020h,000h,002h,000h,007h,062h,052h,022h,052h,022h,022h,025h,000h	; 9930  .%' ....bR"R""%.
	defb 000h,025h,027h,020h,077h,022h,022h,022h,062h,052h,000h,052h,080h,027h,025h,000h	; 9940  .%' w"""bR.R.'%.
	defb 000h,025h,027h,020h,022h,022h,022h,022h,062h,022h,002h,052h,022h,022h,025h,000h	; 9950  .%' """"b".R""%.
	defb 000h,025h,027h,000h,007h,000h,080h,000h,060h,000h,052h,052h,022h,022h,025h,000h	; 9960  .%'.....`.RR""%.
	defb 000h,025h,027h,022h,022h,025h,022h,072h,060h,070h,052h,052h,000h,000h,025h,000h	; 9970  .%'""%"r`pRR..%.
	defb 000h,025h,027h,000h,000h,005h,000h,022h,022h,022h,052h,022h,022h,022h,025h,000h	; 9980  .%'...."""R"""%.
	defb 000h,025h,027h,025h,022h,027h,052h,000h,007h,000h,052h,000h,070h,020h,025h,000h	; 9990  .%'%"'R...R.p %.
	defb 000h,025h,027h,025h,070h,000h,022h,022h,022h,052h,022h,022h,022h,022h,025h,000h	; 99a0  .%'%p."""R""""%.
	defb 000h,025h,027h,005h,025h,052h,078h,000h,000h,052h,000h,000h,007h,020h,025h,000h	; 99b0  .%'.%Rx..R... %.
	defb 000h,025h,027h,022h,022h,022h,022h,022h,052h,022h,022h,022h,022h,025h,025h,000h	; 99c0  .%'"""""R""""%%.
	defb 000h,025h,027h,007h,020h,070h,020h,070h,050h,007h,002h,000h,007h,025h,025h,000h	; 99d0  .%'. p pP....%%.
	defb 000h,025h,021h,025h,025h,025h,025h,025h,022h,022h,052h,022h,022h,022h,025h,000h	; 99e0  .%!%%%%%""R"""%.
	defb 000h,005h,007h,025h,075h,025h,075h,025h,009h,070h,050h,000h,007h,000h,025h,000h	; 99f0  ...%u%u%.pP...%.
	defb 000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; 9a00  ..............P.
	defb 000h,005h,000h,000h,025h,027h,052h,000h,000h,050h,022h,027h,005h,000h,050h,000h	; 9a10  ....%'R..P"'..P.
	defb 000h,085h,007h,000h,025h,022h,052h,000h,000h,050h,022h,022h,005h,000h,057h,000h	; 9a20  ....%"R..P""..W.
	defb 000h,022h,022h,005h,025h,022h,052h,044h,044h,054h,022h,022h,005h,025h,022h,000h	; 9a30  ."".%"RDDT"".%".
	defb 000h,000h,000h,005h,025h,072h,052h,000h,000h,050h,072h,022h,005h,005h,000h,000h	; 9a40  ....%rR..Pr"....
	defb 000h,000h,087h,005h,025h,022h,052h,000h,000h,050h,022h,022h,005h,075h,000h,000h	; 9a50  ....%"R..P"".u..
	defb 000h,025h,022h,002h,025h,022h,052h,000h,000h,050h,022h,022h,005h,022h,052h,000h	; 9a60  .%".%"R..P""."R.
	defb 000h,005h,000h,000h,025h,027h,052h,044h,044h,054h,027h,022h,005h,000h,050h,000h	; 9a70  ....%'RDDT'"..P.
	defb 000h,005h,007h,000h,025h,022h,052h,000h,000h,050h,072h,022h,005h,070h,050h,000h	; 9a80  ....%"R..Pr".pP.
	defb 000h,022h,022h,005h,025h,072h,052h,000h,000h,050h,022h,022h,005h,025h,022h,000h	; 9a90  ."".%rR..P"".%".
	defb 000h,000h,000h,005h,075h,022h,052h,000h,000h,050h,022h,027h,005h,005h,000h,000h	; 9aa0  ....u"R..P"'....
	defb 000h,000h,007h,005h,025h,022h,052h,044h,044h,054h,022h,022h,005h,005h,007h,000h	; 9ab0  ....%"RDDT""....
	defb 000h,025h,022h,002h,025h,027h,052h,000h,000h,050h,022h,072h,005h,022h,052h,000h	; 9ac0  .%".%'R..P"r."R.
	defb 000h,005h,000h,000h,025h,022h,052h,000h,000h,050h,072h,022h,005h,000h,050h,000h	; 9ad0  ....%"R..Pr"..P.
	defb 000h,005h,090h,000h,025h,072h,057h,000h,008h,050h,022h,022h,005h,080h,050h,000h	; 9ae0  ....%rW..P""..P.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 9af0  ."""""""""""""".
	defb 000h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,054h,000h,000h,000h	; 9b00  .DDDDDDDDDDDT...
	defb 000h,000h,007h,000h,070h,000h,000h,070h,000h,000h,070h,000h,050h,000h,000h,000h	; 9b10  ....p..p..p.P...
	defb 000h,022h,022h,000h,022h,022h,000h,022h,012h,000h,022h,021h,050h,000h,000h,000h	; 9b20  .""."".".."!P...
	defb 000h,000h,000h,070h,000h,000h,007h,000h,000h,070h,000h,000h,050h,000h,000h,000h	; 9b30  ...p.....p..P...
	defb 000h,002h,020h,021h,002h,020h,012h,002h,010h,022h,002h,020h,050h,000h,000h,000h	; 9b40  .. !. ...". P...
	defb 000h,070h,000h,000h,000h,007h,000h,007h,000h,000h,070h,000h,050h,000h,000h,000h	; 9b50  .p........p.P...
	defb 000h,022h,022h,000h,022h,022h,000h,022h,012h,000h,022h,021h,050h,000h,000h,000h	; 9b60  .""."".".."!P...
	defb 000h,000h,000h,007h,000h,000h,007h,000h,000h,007h,000h,000h,050h,000h,000h,000h	; 9b70  ............P...
	defb 000h,002h,020h,012h,002h,020h,021h,002h,010h,022h,002h,020h,050h,000h,000h,000h	; 9b80  .. .. !..". P...
	defb 000h,000h,007h,000h,000h,007h,000h,000h,007h,000h,070h,000h,050h,000h,000h,000h	; 9b90  ..........p.P...
	defb 000h,022h,022h,000h,022h,022h,000h,022h,012h,000h,022h,021h,050h,000h,000h,000h	; 9ba0  .""."".".."!P...
	defb 000h,008h,000h,090h,000h,000h,000h,000h,000h,080h,000h,000h,050h,000h,080h,000h	; 9bb0  ............P...
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,026h,022h,000h	; 9bc0  .""""""""""""&".
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,026h,022h,000h	; 9bd0  .""""""""""""&".
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h,006h,020h,000h	; 9be0  .""""""""""".. .
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,080h,086h,020h,000h	; 9bf0  .""""""""""".. .
	defb 000h,022h,022h,033h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,062h,000h	; 9c00  .""3""""""""""b.
	defb 000h,002h,007h,030h,000h,000h,070h,000h,008h,000h,090h,000h,000h,000h,062h,000h	; 9c10  ...0..p.......b.
	defb 000h,052h,052h,030h,012h,052h,022h,022h,022h,021h,022h,022h,022h,002h,062h,000h	; 9c20  .RR0.R"""!""".b.
	defb 000h,052h,022h,005h,012h,052h,025h,072h,044h,044h,044h,044h,007h,000h,062h,000h	; 9c30  .R"..R%rDDDD..b.
	defb 000h,052h,020h,052h,010h,022h,055h,022h,007h,000h,007h,070h,022h,005h,062h,000h	; 9c40  .R R."U"...p".b.
	defb 000h,052h,000h,022h,005h,022h,052h,025h,072h,000h,000h,027h,002h,025h,065h,000h	; 9c50  .R."."R%r..'.%e.
	defb 000h,052h,005h,020h,052h,020h,052h,055h,022h,007h,070h,022h,000h,055h,065h,000h	; 9c60  .R. R RU".p".Ue.
	defb 000h,052h,055h,007h,052h,005h,052h,052h,025h,002h,020h,002h,020h,055h,062h,000h	; 9c70  .RU.R.RR%. . Ub.
	defb 000h,052h,055h,005h,050h,052h,050h,022h,055h,012h,022h,000h,052h,055h,062h,000h	; 9c80  .RU.PRP"U.".RUb.
	defb 000h,072h,055h,055h,058h,022h,055h,022h,052h,015h,000h,050h,055h,057h,062h,000h	; 9c90  .rUUX"U"R..PUWb.
	defb 000h,052h,075h,000h,055h,020h,052h,020h,022h,015h,070h,052h,055h,025h,062h,000h	; 9ca0  .Ru.U R ".pRU%b.
	defb 000h,022h,052h,022h,022h,007h,022h,005h,022h,005h,020h,055h,085h,055h,062h,000h	; 9cb0  ."R"".".". U.Ub.
	defb 000h,052h,055h,055h,055h,005h,020h,055h,050h,085h,055h,075h,000h,055h,062h,000h	; 9cc0  .RUUU. UP.Uu.Ub.
	defb 000h,052h,050h,005h,007h,050h,000h,025h,055h,025h,055h,022h,022h,052h,062h,000h	; 9cd0  .RP..P.%U%U""Rb.
	defb 000h,072h,050h,052h,022h,022h,005h,000h,000h,055h,075h,000h,000h,050h,060h,000h	; 9ce0  .rPR""...Uu..P`.
	defb 000h,022h,022h,052h,055h,075h,025h,022h,022h,055h,022h,022h,022h,022h,022h,000h	; 9cf0  .""RUu%""U""""".
	defb 000h,022h,022h,022h,022h,022h,022h,000h,000h,022h,022h,022h,033h,022h,002h,000h	; 9d00  ."""""".."""3"..
	defb 000h,042h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,020h,002h,062h,000h	; 9d10  .BDDDDDDDDDD .b.
	defb 000h,002h,025h,022h,022h,022h,022h,005h,060h,042h,044h,044h,045h,044h,064h,000h	; 9d20  ..%"""".`BDDEDd.
	defb 000h,009h,075h,073h,077h,007h,000h,005h,060h,072h,000h,077h,005h,000h,067h,000h	; 9d30  ..usw...`r.w..g.
	defb 000h,022h,025h,022h,022h,023h,022h,005h,060h,022h,052h,022h,012h,052h,062h,000h	; 9d40  ."%""#".`"R".Rb.
	defb 000h,002h,055h,055h,005h,000h,070h,005h,060h,072h,050h,000h,000h,050h,060h,000h	; 9d50  ..UU..p.`rP..P`.
	defb 000h,072h,000h,073h,005h,070h,027h,005h,060h,032h,050h,030h,033h,050h,067h,000h	; 9d60  .r.s.p'.`2P03Pg.
	defb 000h,022h,022h,022h,012h,022h,022h,005h,060h,072h,050h,008h,070h,057h,053h,000h	; 9d70  ."""."".`rP.pWS.
	defb 000h,002h,070h,073h,007h,003h,020h,005h,060h,022h,022h,022h,025h,022h,052h,000h	; 9d80  ..ps.. .`"""%"R.
	defb 000h,002h,030h,033h,003h,003h,020h,045h,054h,072h,000h,000h,005h,070h,067h,000h	; 9d90  ..03.. ETr...pg.
	defb 000h,002h,077h,007h,077h,073h,020h,075h,058h,032h,007h,000h,005h,022h,052h,000h	; 9da0  ..w.ws uX2..."R.
	defb 000h,052h,022h,012h,022h,022h,025h,022h,022h,022h,022h,025h,022h,022h,052h,000h	; 9db0  .R".""%""""%""R.
	defb 000h,052h,044h,044h,044h,044h,025h,022h,040h,044h,044h,045h,003h,044h,054h,000h	; 9dc0  .RDDDD%"@DDE.DT.
	defb 000h,052h,070h,000h,077h,007h,005h,070h,005h,007h,007h,005h,053h,007h,027h,000h	; 9dd0  .Rp.w..p....S.'.
	defb 000h,022h,025h,052h,023h,025h,022h,021h,025h,032h,012h,022h,022h,052h,022h,000h	; 9de0  ."%R#%"!%2.""R".
	defb 000h,070h,075h,057h,008h,005h,000h,000h,005h,000h,000h,000h,070h,057h,077h,000h	; 9df0  .puW........pWw.
	defb 000h,055h,020h,022h,022h,058h,033h,003h,033h,053h,028h,022h,022h,050h,035h,000h	; 9e00  .U ""X3.3S(""P5.
	defb 000h,035h,055h,070h,050h,035h,055h,055h,055h,035h,055h,070h,050h,035h,055h,000h	; 9e10  .5UpP5UUU5UpP5U.
	defb 000h,057h,053h,052h,052h,053h,027h,052h,022h,057h,053h,052h,052h,053h,027h,000h	; 9e20  .WSRRS'R"WSRRS'.
	defb 000h,002h,035h,055h,035h,005h,002h,055h,005h,002h,035h,055h,035h,005h,052h,000h	; 9e30  ..5U5..U..5U5.R.
	defb 000h,020h,055h,053h,053h,025h,050h,000h,050h,020h,055h,053h,053h,025h,000h,000h	; 9e40  . USS%P.P USS%..
	defb 000h,025h,050h,055h,055h,020h,005h,022h,002h,025h,050h,055h,055h,020h,025h,000h	; 9e50  .%PUU .".%PUU %.
	defb 000h,025h,005h,000h,000h,025h,025h,070h,020h,025h,005h,000h,000h,025h,095h,000h	; 9e60  .%...%%p %...%..
	defb 000h,025h,050h,055h,055h,020h,005h,022h,002h,025h,050h,055h,055h,020h,025h,000h	; 9e70  .%PUU .".%PUU %.
	defb 000h,020h,055h,053h,053h,025h,050h,000h,050h,020h,055h,053h,053h,025h,000h,000h	; 9e80  . USS%P.P USS%..
	defb 000h,001h,035h,055h,035h,005h,002h,055h,005h,002h,035h,055h,035h,005h,052h,000h	; 9e90  ..5U5..U..5U5.R.
	defb 000h,057h,053h,052h,052h,053h,027h,052h,022h,057h,053h,052h,052h,053h,027h,000h	; 9ea0  .WSRRS'R"WSRRS'.
	defb 000h,035h,055h,070h,050h,035h,055h,055h,055h,035h,055h,070h,050h,035h,055h,000h	; 9eb0  .5UpP5UUU5UpP5U.
	defb 000h,053h,020h,022h,022h,050h,033h,053h,033h,053h,020h,022h,022h,050h,033h,000h	; 9ec0  .S ""P3S3S ""P3.
	defb 000h,053h,050h,070h,050h,050h,033h,055h,035h,053h,050h,070h,050h,050h,033h,000h	; 9ed0  .SPpPP3U5SPpPP3.
	defb 000h,053h,050h,052h,052h,058h,035h,055h,035h,055h,058h,052h,052h,050h,033h,000h	; 9ee0  .SPRRX5U5UXRRP3.
	defb 000h,035h,035h,055h,035h,035h,055h,055h,055h,035h,035h,055h,035h,035h,055h,000h	; 9ef0  .55U55UUU55U55U.
	defb 000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f00  ................
	defb 000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9f10  ................
	defb 000h,022h,022h,022h,022h,022h,022h,022h,052h,022h,070h,000h,000h,000h,009h,000h	; 9f20  ."""""""R"p.....
	defb 000h,000h,000h,000h,000h,000h,008h,000h,050h,022h,021h,033h,033h,033h,053h,000h	; 9f30  ........P"!333S.
	defb 000h,007h,050h,055h,055h,055h,055h,055h,050h,000h,000h,000h,000h,000h,050h,000h	; 9f40  ..PUUUUUP.....P.
	defb 000h,072h,050h,000h,055h,055h,055h,055h,050h,070h,070h,050h,022h,022h,052h,000h	; 9f50  .rP.UUUUPppP""R.
	defb 000h,020h,057h,000h,005h,000h,000h,000h,050h,020h,026h,020h,022h,022h,052h,000h	; 9f60  . W.....P & ""R.
	defb 000h,000h,052h,000h,075h,070h,070h,070h,000h,005h,002h,000h,000h,000h,050h,000h	; 9f70  ..R.uppp......P.
	defb 000h,000h,020h,007h,025h,021h,021h,021h,050h,000h,000h,080h,007h,007h,057h,000h	; 9f80  .. .%!!!P.....W.
	defb 000h,000h,000h,002h,005h,000h,000h,000h,000h,005h,000h,020h,025h,022h,052h,000h	; 9f90  ........... %"R.
	defb 000h,000h,000h,000h,005h,000h,000h,000h,050h,000h,000h,000h,005h,000h,000h,000h	; 9fa0  ........P.......
	defb 000h,000h,000h,000h,005h,000h,000h,000h,000h,005h,000h,000h,005h,008h,000h,000h	; 9fb0  ................
	defb 000h,000h,000h,000h,050h,050h,050h,000h,050h,000h,000h,000h,022h,022h,052h,000h	; 9fc0  ....PPP.P...""R.
	defb 000h,000h,000h,000h,000h,005h,005h,005h,000h,005h,000h,000h,000h,000h,050h,000h	; 9fd0  ..............P.
	defb 000h,000h,000h,008h,000h,070h,026h,000h,050h,000h,080h,000h,000h,000h,050h,000h	; 9fe0  .....p&.P.....P.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 9ff0  ."""""""""""""".
	defb 000h,044h,044h,044h,044h,044h,044h,044h,044h,000h,000h,000h,000h,000h,000h,000h	; a000  .DDDDDDDD.......
	defb 000h,000h,000h,070h,000h,000h,000h,000h,000h,085h,000h,000h,000h,000h,000h,000h	; a010  ...p............
	defb 000h,000h,000h,077h,007h,000h,000h,000h,050h,055h,000h,000h,000h,000h,000h,000h	; a020  ...w....PU......
	defb 000h,000h,000h,077h,007h,000h,000h,000h,050h,055h,000h,000h,000h,000h,000h,000h	; a030  ...w....PU......
	defb 000h,000h,070h,007h,000h,000h,000h,000h,055h,000h,000h,000h,000h,000h,000h,000h	; a040  ..p.....U.......
	defb 000h,070h,007h,077h,007h,000h,000h,055h,050h,055h,000h,044h,044h,044h,044h,000h	; a050  .p.w...UPU.DDDD.
	defb 000h,077h,070h,007h,070h,007h,050h,005h,055h,000h,055h,000h,080h,000h,000h,000h	; a060  .wp.p.P.U.U.....
	defb 000h,000h,050h,005h,000h,000h,000h,000h,055h,000h,000h,000h,055h,055h,005h,000h	; a070  ..P.....U...UU..
	defb 000h,080h,050h,055h,000h,000h,000h,000h,055h,005h,000h,000h,077h,077h,007h,000h	; a080  ..PU....U...ww..
	defb 000h,055h,055h,050h,005h,000h,050h,055h,005h,055h,000h,000h,055h,055h,005h,000h	; a090  .UUP..PU.U..UU..
	defb 000h,000h,000h,050h,005h,000h,000h,000h,000h,055h,000h,000h,077h,077h,007h,000h	; a0a0  ...P.....U..ww..
	defb 000h,000h,000h,050h,005h,000h,000h,000h,009h,055h,000h,000h,055h,055h,005h,000h	; a0b0  ...P.....U..UU..
	defb 000h,022h,022h,022h,022h,022h,022h,025h,022h,022h,022h,022h,022h,022h,022h,000h	; a0c0  .""""""%""""""".
	defb 000h,000h,000h,000h,000h,000h,000h,005h,000h,000h,000h,000h,000h,000h,000h,000h	; a0d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,005h,000h,000h,000h,000h,000h,000h,000h,000h	; a0e0  ................
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; a0f0  ."""""""""""""".
	defb 000h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,000h	; a100  .@..............
	defb 000h,005h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,050h,000h	; a110  ..""""""""""""P.
	defb 000h,005h,002h,000h,020h,000h,007h,070h,002h,000h,000h,000h,002h,020h,050h,000h	; a120  .... ..p..... P.
	defb 000h,005h,002h,007h,020h,022h,012h,022h,002h,000h,000h,000h,002h,020h,050h,000h	; a130  .... "."..... P.
	defb 000h,005h,012h,022h,022h,000h,000h,020h,070h,008h,007h,000h,002h,027h,050h,000h	; a140  ..."".. p....'P.
	defb 000h,005h,002h,000h,002h,000h,000h,020h,022h,022h,022h,022h,022h,022h,050h,000h	; a150  ....... """"""P.
	defb 000h,005h,002h,007h,002h,000h,000h,020h,000h,000h,000h,002h,000h,020h,050h,000h	; a160  ....... ..... P.
	defb 000h,005h,022h,022h,002h,070h,080h,020h,000h,000h,000h,002h,000h,020h,050h,000h	; a170  .."".p. ..... P.
	defb 000h,005h,002h,000h,022h,022h,022h,022h,002h,000h,000h,002h,070h,020h,050h,000h	; a180  ....""""....p P.
	defb 000h,005h,002h,000h,000h,020h,000h,000h,072h,000h,008h,022h,021h,022h,050h,000h	; a190  ..... ..r.."!"P.
	defb 000h,005h,002h,007h,070h,020h,000h,000h,022h,022h,022h,002h,000h,020h,050h,000h	; a1a0  ....p ..""".. P.
	defb 000h,005h,022h,012h,022h,022h,000h,000h,002h,000h,002h,000h,000h,020h,050h,000h	; a1b0  ..".""....... P.
	defb 000h,005h,002h,007h,072h,000h,080h,007h,072h,000h,002h,007h,000h,020h,050h,000h	; a1c0  ....r...r.... P.
	defb 000h,005h,022h,012h,022h,022h,022h,022h,022h,021h,022h,022h,012h,022h,050h,000h	; a1d0  .."."""""!""."P.
	defb 000h,005h,000h,000h,000h,000h,000h,009h,000h,000h,080h,000h,000h,000h,050h,000h	; a1e0  ..............P.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; a1f0  ."""""""""""""".
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a200  ................
	defb 000h,000h,000h,040h,044h,006h,000h,000h,040h,044h,000h,000h,004h,000h,044h,000h	; a210  ...@D...@D....D.
	defb 000h,005h,000h,005h,040h,032h,033h,033h,003h,000h,022h,022h,030h,053h,000h,000h	; a220  ....@233..""0S..
	defb 000h,075h,000h,075h,000h,002h,000h,073h,000h,000h,000h,000h,000h,050h,070h,000h	; a230  .u.u...s.....Pp.
	defb 000h,022h,045h,033h,005h,053h,000h,033h,032h,010h,011h,021h,002h,025h,021h,000h	; a240  ."E3.S.32..!.%!.
	defb 000h,070h,005h,078h,005h,053h,000h,073h,000h,000h,000h,000h,000h,005h,000h,000h	; a250  .p.x.S.s........
	defb 000h,025h,042h,035h,003h,053h,005h,033h,052h,010h,000h,000h,001h,005h,000h,000h	; a260  .%B5.S.3R.......
	defb 000h,075h,000h,075h,000h,003h,055h,000h,053h,000h,072h,027h,000h,005h,000h,000h	; a270  .u.u..U.S.r'....
	defb 000h,022h,045h,033h,005h,003h,050h,005h,053h,000h,020h,052h,044h,005h,007h,000h	; a280  ."E3..P.S. RD...
	defb 000h,078h,005h,070h,005h,003h,000h,055h,053h,000h,000h,050h,000h,022h,021h,000h	; a290  .x.p...US..P."!.
	defb 000h,025h,042h,035h,003h,003h,000h,050h,053h,000h,008h,050h,000h,000h,000h,000h	; a2a0  .%B5...PS..P....
	defb 000h,075h,000h,075h,008h,003h,000h,000h,053h,033h,033h,033h,033h,005h,007h,000h	; a2b0  .u.u....S3333...
	defb 000h,022h,045h,033h,005h,003h,000h,000h,053h,002h,070h,070h,020h,025h,021h,000h	; a2c0  ."E3....S.pp %!.
	defb 000h,070h,005h,070h,005h,003h,000h,000h,053h,052h,032h,032h,022h,005h,000h,000h	; a2d0  .p.p....SR22"...
	defb 000h,025h,042h,033h,003h,083h,077h,025h,050h,052h,070h,070h,000h,005h,000h,000h	; a2e0  .%B3..w%PRpp....
	defb 000h,005h,009h,000h,000h,022h,022h,022h,033h,022h,023h,023h,023h,023h,033h,000h	; a2f0  ....."""3"####3.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,000h,000h,000h,050h,000h	; a300  ..............P.
	defb 000h,080h,004h,000h,000h,000h,000h,094h,000h,006h,000h,000h,004h,000h,050h,000h	; a310  ..............P.
	defb 000h,050h,050h,000h,000h,000h,050h,050h,000h,006h,000h,050h,050h,000h,050h,000h	; a320  .PP...PP...PP.P.
	defb 000h,005h,050h,005h,000h,000h,005h,000h,005h,006h,000h,005h,000h,005h,050h,000h	; a330  ..P...........P.
	defb 000h,020h,057h,050h,000h,050h,020h,027h,050h,006h,050h,020h,027h,050h,054h,000h	; a340  . WP.P 'P.P 'PT.
	defb 000h,020h,052h,000h,044h,054h,028h,022h,050h,044h,054h,028h,025h,000h,050h,000h	; a350  . R.DT("PDT(%.P.
	defb 000h,023h,052h,022h,021h,032h,022h,023h,032h,022h,021h,032h,025h,021h,052h,000h	; a360  .#R"!2"#2"!2%!R.
	defb 000h,002h,050h,000h,001h,020h,000h,027h,022h,000h,027h,020h,005h,001h,050h,000h	; a370  ..P.. .'".' ..P.
	defb 000h,042h,054h,044h,041h,024h,054h,042h,044h,054h,044h,044h,045h,042h,054h,000h	; a380  .BTDA$TBDTDDEBT.
	defb 000h,002h,050h,000h,001h,020h,050h,002h,020h,050h,051h,020h,008h,007h,050h,000h	; a390  ..P.. P. PQ ..P.
	defb 000h,012h,053h,032h,012h,023h,052h,022h,023h,032h,051h,023h,032h,012h,052h,000h	; a3a0  ..S2.#R"#2Q#2.R.
	defb 000h,010h,022h,022h,000h,020h,052h,022h,000h,000h,051h,022h,000h,010h,052h,000h	; a3b0  .."". R"..Q"..R.
	defb 000h,000h,050h,044h,004h,044h,052h,042h,004h,044h,051h,042h,004h,044h,052h,000h	; a3c0  ..PD.DRB.DQB.DR.
	defb 000h,000h,052h,002h,070h,000h,052h,002h,070h,000h,052h,000h,070h,000h,052h,000h	; a3d0  ..R.p.R.p.R.p.R.
	defb 000h,070h,052h,002h,030h,000h,052h,002h,030h,000h,052h,002h,030h,000h,052h,000h	; a3e0  .pR.0.R.0.R.0.R.
	defb 000h,012h,050h,010h,032h,022h,050h,020h,032h,022h,050h,020h,032h,012h,050h,000h	; a3f0  ..P.2"P 2"P 2.P.
	defb 000h,092h,044h,044h,044h,054h,055h,033h,033h,033h,033h,033h,033h,033h,025h,000h	; a400  ..DDDTU3333333%.
	defb 000h,022h,074h,044h,044h,033h,053h,055h,033h,033h,033h,033h,033h,033h,025h,000h	; a410  ."tDD3SU333333%.
	defb 000h,022h,027h,074h,044h,044h,033h,053h,055h,033h,033h,033h,033h,033h,025h,000h	; a420  ."'tDD3SU33333%.
	defb 000h,022h,022h,027h,074h,044h,044h,033h,053h,055h,033h,033h,033h,033h,025h,000h	; a430  .""'tDD3SU3333%.
	defb 000h,032h,023h,022h,027h,074h,044h,044h,033h,053h,055h,033h,033h,033h,025h,000h	; a440  .2#"'tDD3SU333%.
	defb 000h,032h,033h,023h,022h,027h,074h,044h,044h,033h,053h,055h,033h,033h,025h,000h	; a450  .23#"'tDD3SU33%.
	defb 000h,032h,033h,055h,025h,022h,027h,074h,044h,044h,033h,053h,055h,033h,025h,000h	; a460  .23U%"'tDD3SU3%.
	defb 000h,032h,033h,035h,055h,025h,022h,027h,074h,044h,044h,033h,053h,055h,025h,000h	; a470  .235U%"'tDD3SU%.
	defb 000h,062h,044h,034h,033h,055h,025h,022h,027h,074h,044h,044h,033h,053h,025h,000h	; a480  .bD43U%"'tDD3S%.
	defb 000h,062h,046h,044h,034h,033h,055h,025h,022h,027h,074h,044h,044h,033h,025h,000h	; a490  .bFD43U%"'tDD3%.
	defb 000h,062h,042h,047h,044h,034h,033h,055h,025h,022h,027h,074h,044h,044h,025h,000h	; a4a0  .bBGD43U%"'tDD%.
	defb 000h,062h,072h,042h,047h,044h,034h,033h,055h,023h,022h,027h,074h,044h,025h,000h	; a4b0  .brBGD43U#"'tD%.
	defb 000h,062h,022h,072h,042h,047h,044h,034h,053h,053h,055h,022h,027h,033h,025h,000h	; a4c0  .b"rBGD4SSU"'3%.
	defb 000h,062h,066h,022h,072h,042h,087h,048h,054h,053h,053h,023h,052h,055h,025h,000h	; a4d0  .bf"rB.HTSS#RU%.
	defb 000h,062h,066h,066h,022h,072h,022h,042h,054h,053h,053h,033h,053h,033h,025h,000h	; a4e0  .bff"r"BTSS3S3%.
	defb 000h,062h,066h,066h,076h,022h,032h,033h,053h,055h,053h,055h,055h,033h,025h,000h	; a4f0  .bffv"23SUSUU3%.
	defb 000h,002h,000h,000h,000h,050h,005h,000h,000h,020h,002h,000h,000h,000h,020h,000h	; a500  .....P... .... .
	defb 000h,042h,044h,044h,044h,055h,055h,044h,044h,022h,022h,044h,044h,034h,020h,000h	; a510  .BDDDUUDD""DD4 .
	defb 000h,002h,000h,000h,000h,055h,055h,005h,020h,022h,022h,000h,000h,000h,023h,000h	; a520  .....UU. ""...#.
	defb 000h,002h,000h,000h,000h,055h,055h,005h,020h,022h,022h,000h,000h,000h,020h,000h	; a530  .....UU. ""... .
	defb 000h,002h,000h,000h,000h,055h,055h,055h,022h,022h,022h,000h,000h,000h,020h,000h	; a540  .....UUU"""... .
	defb 000h,002h,000h,000h,000h,055h,055h,055h,022h,022h,022h,000h,000h,000h,020h,000h	; a550  .....UUU"""... .
	defb 000h,002h,000h,000h,000h,055h,055h,055h,022h,022h,022h,000h,000h,000h,020h,000h	; a560  .....UUU"""... .
	defb 000h,002h,000h,000h,000h,055h,055h,055h,072h,022h,022h,000h,000h,000h,020h,000h	; a570  .....UUUr""... .
	defb 000h,002h,000h,000h,000h,055h,055h,055h,022h,022h,022h,000h,000h,000h,020h,000h	; a580  .....UUU"""... .
	defb 000h,002h,000h,000h,000h,055h,055h,055h,022h,022h,022h,000h,000h,000h,020h,000h	; a590  .....UUU"""... .
	defb 000h,002h,000h,000h,000h,055h,055h,055h,022h,022h,022h,000h,000h,000h,020h,000h	; a5a0  .....UUU"""... .
	defb 000h,002h,000h,000h,000h,050h,055h,055h,022h,022h,002h,000h,000h,000h,020h,000h	; a5b0  .....PUU"".... .
	defb 000h,002h,000h,000h,000h,000h,055h,055h,022h,022h,000h,000h,000h,000h,020h,000h	; a5c0  ......UU"".... .
	defb 000h,002h,000h,000h,000h,000h,050h,055h,022h,002h,000h,000h,000h,000h,020h,000h	; a5d0  ......PU"..... .
	defb 000h,002h,000h,000h,000h,000h,000h,055h,022h,000h,000h,000h,000h,000h,020h,000h	; a5e0  .......U"..... .
	defb 000h,082h,088h,098h,000h,000h,000h,050h,002h,000h,000h,000h,000h,000h,020h,000h	; a5f0  .......P...... .
	defb 000h,092h,020h,005h,000h,000h,050h,055h,055h,055h,055h,055h,055h,005h,002h,000h	; a600  .. ...PUUUUUU...
	defb 000h,052h,078h,028h,052h,022h,002h,000h,000h,000h,000h,000h,080h,082h,062h,000h	; a610  .Rx(R"........b.
	defb 000h,052h,051h,000h,052h,025h,002h,022h,022h,022h,022h,022h,022h,002h,062h,000h	; a620  .RQ.R%."""""".b.
	defb 000h,052h,051h,071h,020h,025h,002h,052h,000h,000h,000h,000h,000h,000h,062h,000h	; a630  .RQq %.R......b.
	defb 000h,052h,051h,051h,007h,005h,007h,005h,020h,022h,022h,022h,022h,022h,062h,000h	; a640  .RQQ.... """""b.
	defb 000h,052h,051h,055h,021h,052h,002h,002h,002h,000h,000h,000h,000h,080h,062h,000h	; a650  .RQU!R........b.
	defb 000h,052h,051h,051h,007h,050h,002h,002h,005h,022h,022h,022h,022h,022h,062h,000h	; a660  .RQQ.P..."""""b.
	defb 000h,052h,055h,051h,021h,052h,002h,005h,002h,000h,000h,000h,000h,000h,060h,000h	; a670  .RUQ!R........`.
	defb 000h,052h,051h,051h,007h,050h,002h,005h,022h,022h,022h,022h,024h,025h,051h,000h	; a680  .RQQ.P..""""$%Q.
	defb 000h,052h,050h,055h,021h,052h,002h,000h,002h,020h,022h,044h,024h,025h,057h,000h	; a690  .RPU!R... "D$%W.
	defb 000h,052h,051h,050h,007h,050h,002h,007h,020h,000h,040h,024h,022h,025h,051h,000h	; a6a0  .RQP.P.. .@$"%Q.
	defb 000h,052h,051h,055h,021h,052h,002h,002h,007h,022h,024h,002h,000h,025h,057h,000h	; a6b0  .RQU!R..."$..%W.
	defb 000h,052h,055h,051h,007h,050h,002h,002h,002h,070h,020h,022h,022h,025h,051h,000h	; a6c0  .RUQ.P...p ""%Q.
	defb 000h,052h,051h,051h,021h,052h,002h,002h,002h,025h,070h,077h,077h,025h,057h,000h	; a6d0  .RQQ!R...%pww%W.
	defb 000h,002h,000h,000h,077h,050h,002h,000h,000h,005h,020h,022h,022h,025h,051h,000h	; a6e0  ....wP.... ""%Q.
	defb 000h,022h,022h,022h,052h,057h,050h,022h,005h,025h,042h,040h,040h,025h,057h,000h	; a6f0  ."""RWP".%B@@%W.
	defb 000h,042h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,026h,000h	; a700  .BDDDDDDDDDDDD&.
	defb 000h,042h,011h,014h,041h,024h,022h,004h,022h,044h,044h,022h,022h,042h,026h,000h	; a710  .B..A$"."DD""B&.
	defb 000h,042h,011h,011h,041h,022h,022h,042h,022h,044h,044h,022h,022h,042h,026h,000h	; a720  .B..A""B"DD""B&.
	defb 000h,042h,011h,011h,041h,022h,020h,042h,022h,044h,044h,022h,044h,044h,026h,000h	; a730  .B..A" B"DD"DD&.
	defb 000h,042h,011h,011h,041h,022h,022h,042h,022h,022h,042h,022h,022h,044h,026h,000h	; a740  .B..A""B""B""D&.
	defb 000h,042h,011h,010h,041h,022h,024h,042h,022h,022h,042h,022h,044h,044h,026h,000h	; a750  .B..A"$B""B"DD&.
	defb 000h,052h,044h,044h,044h,044h,044h,005h,045h,044h,044h,044h,044h,044h,026h,000h	; a760  .RDDDDD.EDDDDD&.
	defb 000h,052h,044h,044h,044h,044h,044h,005h,045h,044h,044h,044h,044h,044h,026h,000h	; a770  .RDDDDD.EDDDDD&.
	defb 000h,052h,040h,044h,044h,044h,044h,005h,045h,044h,044h,044h,044h,044h,026h,000h	; a780  .R@DDDD.EDDDDD&.
	defb 000h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,090h,020h,000h	; a790  .R............ .
	defb 000h,052h,022h,022h,022h,022h,025h,002h,023h,052h,025h,022h,022h,052h,021h,000h	; a7a0  .R""""%.#R%""R!.
	defb 000h,052h,022h,022h,022h,022h,025h,002h,022h,050h,020h,022h,022h,052h,021h,000h	; a7b0  .R""""%."P ""R!.
	defb 000h,052h,022h,033h,033h,013h,025h,002h,002h,005h,022h,022h,022h,002h,021h,000h	; a7c0  .R"33.%...""".!.
	defb 000h,052h,022h,077h,077h,017h,025h,002h,052h,020h,022h,077h,077h,007h,021h,000h	; a7d0  .R"ww.%.R "ww.!.
	defb 000h,052h,022h,000h,000h,000h,020h,000h,052h,022h,022h,088h,088h,028h,022h,000h	; a7e0  .R"... .R""..(".
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; a7f0  ."""""""""""""".
	defb 000h,002h,000h,000h,000h,000h,000h,000h,005h,000h,000h,000h,000h,000h,000h,000h	; a800  ................
	defb 000h,082h,000h,000h,000h,000h,000h,000h,005h,000h,000h,000h,000h,000h,080h,000h	; a810  ................
	defb 000h,022h,000h,044h,044h,044h,044h,044h,045h,044h,044h,044h,044h,004h,020h,000h	; a820  .".DDDDDEDDDD. .
	defb 000h,022h,072h,000h,000h,000h,000h,000h,005h,000h,000h,000h,000h,070h,022h,000h	; a830  ."r..........p".
	defb 000h,022h,022h,007h,044h,044h,044h,044h,045h,044h,044h,044h,004h,027h,022h,000h	; a840  ."".DDDDEDDD.'".
	defb 000h,022h,022h,072h,000h,000h,000h,000h,005h,000h,000h,000h,070h,022h,022h,000h	; a850  .""r........p"".
	defb 000h,022h,022h,022h,007h,044h,044h,044h,045h,044h,044h,004h,027h,022h,022h,000h	; a860  .""".DDDEDD.'"".
	defb 000h,022h,022h,022h,072h,000h,000h,000h,005h,000h,000h,070h,022h,022h,022h,000h	; a870  ."""r......p""".
	defb 000h,022h,022h,022h,022h,007h,044h,044h,045h,044h,004h,027h,022h,022h,022h,000h	; a880  ."""".DDED.'""".
	defb 000h,022h,022h,022h,022h,072h,000h,000h,005h,000h,070h,022h,022h,022h,022h,000h	; a890  .""""r....p"""".
	defb 000h,022h,022h,022h,022h,022h,007h,044h,045h,004h,027h,022h,022h,022h,022h,000h	; a8a0  .""""".DE.'"""".
	defb 000h,022h,022h,022h,022h,022h,072h,000h,005h,070h,022h,022h,022h,022h,022h,000h	; a8b0  ."""""r..p""""".
	defb 000h,022h,022h,022h,022h,022h,022h,000h,005h,020h,022h,022h,022h,022h,022h,000h	; a8c0  ."""""".. """"".
	defb 000h,022h,022h,022h,022h,022h,000h,000h,095h,000h,020h,022h,022h,022h,022h,000h	; a8d0  .""""".... """".
	defb 000h,022h,022h,022h,022h,078h,020h,022h,025h,022h,070h,028h,022h,022h,022h,000h	; a8e0  .""""x "%"p(""".
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; a8f0  ."""""""""""""".
	defb 000h,045h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,004h,000h,000h	; a900  .EDDDDDDDDDDD...
	defb 000h,085h,052h,052h,002h,052h,052h,082h,052h,052h,002h,002h,000h,022h,022h,000h	; a910  ..RR.RR.RR..."".
	defb 000h,005h,052h,052h,002h,052h,052h,002h,052h,052h,002h,002h,022h,022h,022h,000h	; a920  ..RR.RR.RR..""".
	defb 000h,005h,044h,054h,004h,044h,054h,004h,044h,054h,004h,002h,000h,022h,022h,000h	; a930  ..DT.DT.DT..."".
	defb 000h,005h,052h,052h,002h,052h,052h,002h,052h,052h,002h,022h,002h,002h,000h,000h	; a940  ..RR.RR.RR."....
	defb 000h,005h,052h,052h,002h,052h,052h,002h,052h,052h,002h,072h,077h,002h,002h,000h	; a950  ..RR.RR.RR.rw...
	defb 000h,005h,054h,044h,004h,054h,044h,004h,054h,044h,004h,022h,022h,072h,077h,000h	; a960  ..TD.TD.TD.""rw.
	defb 000h,005h,052h,052h,002h,052h,052h,002h,052h,052h,002h,002h,000h,022h,022h,000h	; a970  ..RR.RR.RR..."".
	defb 000h,005h,052h,052h,002h,052h,052h,002h,052h,052h,002h,002h,002h,002h,002h,000h	; a980  ..RR.RR.RR......
	defb 000h,005h,044h,054h,004h,044h,054h,004h,044h,054h,004h,002h,002h,002h,000h,000h	; a990  ..DT.DT.DT......
	defb 000h,005h,052h,052h,082h,052h,052h,002h,052h,052h,082h,052h,052h,022h,020h,000h	; a9a0  ..RR.RR.RR.RR" .
	defb 000h,005h,052h,052h,002h,052h,052h,002h,052h,052h,002h,052h,052h,022h,020h,000h	; a9b0  ..RR.RR.RR.RR" .
	defb 000h,005h,054h,044h,004h,054h,044h,004h,054h,044h,004h,050h,050h,000h,095h,000h	; a9c0  ..TD.TD.TD.PP...
	defb 000h,005h,052h,052h,002h,052h,052h,002h,052h,052h,002h,022h,022h,022h,022h,000h	; a9d0  ..RR.RR.RR."""".
	defb 000h,005h,040h,057h,000h,040h,057h,000h,040h,057h,000h,022h,022h,022h,022h,000h	; a9e0  ..@W.@W.@W."""".
	defb 000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,000h,000h,000h,000h	; aa00  ................
	defb 000h,000h,000h,007h,000h,000h,000h,000h,000h,000h,006h,000h,000h,000h,000h,000h	; aa10  ................
	defb 000h,033h,033h,033h,053h,033h,033h,033h,003h,000h,006h,000h,000h,000h,000h,000h	; aa20  .333S333........
	defb 000h,000h,000h,000h,050h,044h,044h,044h,044h,044h,006h,000h,070h,000h,000h,000h	; aa30  ....PDDDDD..p...
	defb 000h,000h,000h,000h,050h,000h,000h,033h,005h,000h,033h,033h,033h,053h,033h,000h	; aa40  ....P..3..333S3.
	defb 000h,000h,000h,000h,050h,000h,000h,033h,005h,000h,000h,000h,000h,050h,000h,000h	; aa50  ....P..3.....P..
	defb 000h,000h,000h,080h,050h,000h,000h,033h,005h,000h,000h,000h,087h,050h,000h,000h	; aa60  ....P..3.....P..
	defb 000h,033h,035h,033h,033h,000h,000h,033h,033h,033h,033h,035h,033h,033h,033h,000h	; aa70  .3533..33335333.
	defb 000h,000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,005h,000h,000h,000h,000h	; aa80  ................
	defb 000h,000h,005h,000h,000h,000h,000h,000h,008h,000h,000h,005h,000h,000h,000h,000h	; aa90  ................
	defb 000h,033h,033h,033h,033h,053h,033h,033h,033h,033h,033h,005h,000h,000h,000h,000h	; aaa0  .3333S33333.....
	defb 000h,000h,000h,000h,000h,050h,000h,000h,000h,000h,000h,005h,000h,000h,000h,000h	; aab0  .....P..........
	defb 000h,000h,000h,000h,070h,050h,044h,044h,044h,044h,044h,005h,000h,007h,000h,000h	; aac0  ....pPDDDDD.....
	defb 000h,000h,000h,035h,033h,033h,003h,000h,000h,000h,000h,033h,033h,033h,053h,000h	; aad0  ...533.....333S.
	defb 000h,000h,000h,005h,000h,000h,000h,000h,009h,070h,000h,000h,000h,000h,050h,000h	; aae0  .........p....P.
	defb 000h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,000h	; aaf0  .33333333333333.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab00  ................
	defb 000h,045h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,000h	; ab10  .EDDDDDDDDDDDDD.
	defb 000h,075h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; ab20  .u............P.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,050h,000h	; ab30  ."""""""""""".P.
	defb 000h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,090h,000h,002h,050h,000h	; ab40  .R............P.
	defb 000h,052h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,023h,002h,050h,000h	; ab50  .R3333333333#.P.
	defb 000h,052h,022h,082h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; ab60  .R"...........P.
	defb 000h,052h,022h,022h,022h,022h,022h,022h,022h,022h,002h,000h,000h,000h,050h,000h	; ab70  .R""""""""....P.
	defb 000h,052h,020h,022h,082h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; ab80  .R "..........P.
	defb 000h,052h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h,000h,000h,050h,000h	; ab90  .R"""""""""...P.
	defb 000h,052h,000h,022h,022h,082h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; aba0  .R."".........P.
	defb 000h,052h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,000h,000h,050h,000h	; abb0  .R"""""""""...P.
	defb 000h,052h,000h,020h,022h,022h,082h,000h,000h,000h,077h,077h,000h,000h,050h,000h	; abc0  .R. ""....ww..P.
	defb 000h,052h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,000h,000h,050h,000h	; abd0  .R3333333333..P.
	defb 000h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; abe0  .R............P.
	defb 000h,052h,032h,023h,033h,032h,023h,033h,032h,023h,033h,023h,030h,033h,033h,000h	; abf0  .R2#32#32#3#033.
	defb 000h,025h,088h,022h,022h,022h,022h,002h,000h,000h,049h,054h,020h,022h,022h,000h	; ac00  .%.""""...IT "".
	defb 000h,025h,008h,000h,020h,022h,022h,022h,022h,022h,002h,050h,000h,000h,020h,000h	; ac10  .%.. """"".P.. .
	defb 000h,025h,022h,002h,000h,000h,000h,000h,000h,000h,020h,052h,020h,022h,022h,000h	; ac20  .%"....... R "".
	defb 000h,025h,022h,022h,022h,022h,022h,022h,022h,022h,002h,002h,025h,000h,025h,000h	; ac30  .%""""""""..%.%.
	defb 000h,025h,040h,044h,000h,000h,020h,022h,022h,002h,000h,020h,025h,020h,025h,000h	; ac40  .%@D.. "".. % %.
	defb 000h,025h,050h,000h,022h,022h,022h,022h,022h,002h,002h,022h,025h,007h,025h,000h	; ac50  .%P.""""".."%.%.
	defb 000h,025h,050h,022h,000h,000h,000h,000h,000h,000h,020h,020h,005h,002h,025h,000h	; ac60  .%P"......  ..%.
	defb 000h,025h,005h,002h,020h,022h,022h,022h,022h,022h,022h,020h,022h,050h,022h,000h	; ac70  .%.. """""" "P".
	defb 000h,025h,025h,002h,002h,022h,022h,022h,022h,022h,002h,020h,050h,052h,020h,000h	; ac80  .%%..""""". PR .
	defb 000h,025h,025h,002h,002h,022h,022h,022h,022h,022h,002h,022h,020h,020h,025h,000h	; ac90  .%%.."""""."  %.
	defb 000h,025h,025h,020h,000h,000h,000h,000h,020h,022h,002h,022h,005h,007h,025h,000h	; aca0  .%% .... "."..%.
	defb 000h,025h,020h,020h,022h,022h,022h,022h,002h,022h,002h,022h,005h,002h,025h,000h	; acb0  .%  """"."."..%.
	defb 000h,025h,020h,000h,000h,000h,000h,072h,002h,022h,002h,022h,055h,050h,025h,000h	; acc0  .% ....r."."UP%.
	defb 000h,025h,020h,022h,022h,022h,002h,002h,002h,022h,002h,022h,045h,040h,025h,000h	; acd0  .% """..."."E@%.
	defb 000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,052h,020h,000h	; ace0  ............PR .
	defb 000h,022h,022h,022h,022h,022h,002h,022h,002h,022h,002h,022h,022h,022h,022h,000h	; acf0  ."""""."."."""".
	defb 000h,090h,000h,000h,000h,000h,000h,000h,000h,000h,088h,000h,022h,022h,052h,000h	; ad00  ............""R.
	defb 000h,025h,022h,022h,022h,022h,032h,005h,050h,023h,022h,022h,022h,005h,058h,000h	; ad10  .%""""2.P#""".X.
	defb 000h,005h,000h,025h,000h,000h,030h,005h,050h,003h,000h,000h,020h,025h,022h,000h	; ad20  ...%..0.P... %".
	defb 000h,022h,022h,025h,027h,022h,032h,050h,050h,023h,022h,022h,027h,005h,050h,000h	; ad30  .""%'"2PP#""'.P.
	defb 000h,005h,000h,025h,020h,000h,030h,000h,035h,000h,000h,020h,020h,022h,052h,000h	; ad40  ...% .0.5..  "R.
	defb 000h,025h,022h,022h,020h,000h,033h,050h,030h,003h,000h,020h,020h,005h,050h,000h	; ad50  .%"" .3P0..  .P.
	defb 000h,005h,000h,025h,027h,007h,003h,005h,005h,003h,007h,020h,027h,025h,022h,000h	; ad60  ...%'...... '%".
	defb 000h,022h,022h,025h,020h,022h,050h,000h,050h,020h,022h,022h,020h,005h,057h,000h	; ad70  .""% "P.P "" .W.
	defb 000h,075h,000h,025h,000h,002h,005h,020h,000h,005h,002h,000h,020h,022h,052h,000h	; ad80  .u.%... .... "R.
	defb 000h,025h,022h,022h,002h,020h,050h,000h,050h,020h,000h,022h,022h,005h,050h,000h	; ad90  .%"". P.P ."".P.
	defb 000h,005h,000h,025h,022h,022h,000h,005h,005h,020h,022h,022h,022h,025h,022h,000h	; ada0  ...%""... """%".
	defb 000h,022h,022h,025h,022h,022h,000h,050h,000h,020h,022h,022h,022h,005h,050h,000h	; adb0  .""%"".P. """.P.
	defb 000h,005h,000h,025h,022h,022h,022h,025h,020h,022h,022h,022h,022h,022h,052h,000h	; adc0  ...%"""% """""R.
	defb 000h,025h,022h,022h,022h,022h,022h,025h,020h,022h,022h,002h,000h,000h,050h,000h	; add0  .%"""""% ""...P.
	defb 000h,005h,000h,000h,000h,000h,000h,025h,000h,000h,000h,000h,000h,000h,050h,000h	; ade0  .......%......P.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; adf0  ."""""""""""""".
	defb 000h,049h,044h,004h,020h,040h,044h,044h,044h,044h,004h,020h,000h,044h,044h,000h	; ae00  .ID. @DDDD. .DD.
	defb 000h,022h,022h,022h,025h,025h,022h,022h,022h,022h,022h,025h,022h,022h,022h,000h	; ae10  ."""%%"""""%""".
	defb 000h,042h,044h,024h,025h,025h,044h,046h,044h,046h,024h,025h,045h,044h,020h,000h	; ae20  .BD$%%DFDF$%ED .
	defb 000h,002h,000h,028h,025h,025h,020h,022h,022h,022h,020h,025h,005h,022h,050h,000h	; ae30  ...(%% """ %."P.
	defb 000h,002h,033h,033h,035h,035h,030h,000h,003h,030h,020h,035h,045h,000h,022h,000h	; ae40  ..33550..0 5E.".
	defb 000h,002h,000h,020h,025h,025h,020h,000h,002h,020h,020h,025h,005h,022h,027h,000h	; ae50  ... %% ..  %."'.
	defb 000h,002h,000h,020h,025h,025h,030h,000h,003h,020h,020h,025h,005h,022h,020h,000h	; ae60  ... %%0..  %." .
	defb 000h,022h,022h,022h,025h,025h,040h,047h,044h,047h,020h,025h,025h,022h,022h,000h	; ae70  ."""%%@GDG %%"".
	defb 000h,000h,000h,000h,000h,025h,020h,022h,021h,022h,020h,025h,005h,000h,005h,000h	; ae80  .....% "!" %....
	defb 000h,022h,020h,002h,022h,025h,000h,000h,000h,000h,020h,025h,022h,022h,052h,000h	; ae90  ." ."%.... %""R.
	defb 000h,027h,022h,020h,002h,025h,020h,020h,022h,020h,020h,005h,004h,004h,050h,000h	; aea0  .'" .%  "  ...P.
	defb 000h,022h,027h,022h,020h,025h,072h,020h,022h,070h,022h,035h,080h,020h,054h,000h	; aeb0  ."'" %r "p"5. T.
	defb 000h,020h,022h,027h,002h,025h,020h,022h,027h,022h,020h,035h,033h,033h,050h,000h	; aec0  . "'.% "'" 533P.
	defb 000h,022h,020h,022h,027h,025h,020h,020h,022h,020h,020h,000h,004h,004h,050h,000h	; aed0  ." "'%  "  ...P.
	defb 000h,020h,022h,020h,002h,025h,022h,002h,002h,022h,022h,035h,080h,020h,054h,000h	; aee0  . " .%"..""5. T.
	defb 000h,022h,000h,000h,000h,005h,000h,000h,002h,000h,000h,035h,033h,033h,050h,000h	; aef0  .".........533P.
	defb 000h,000h,000h,004h,000h,045h,024h,054h,044h,022h,002h,004h,050h,044h,025h,000h	; af00  .....E$TD"..PD%.
	defb 000h,025h,054h,020h,025h,005h,042h,054h,070h,000h,004h,020h,005h,002h,054h,000h	; af10  .%T %.BTp.. ..T.
	defb 000h,005h,022h,045h,045h,002h,052h,020h,040h,022h,020h,004h,052h,052h,022h,000h	; af20  .."EE.R @" .RR".
	defb 000h,053h,050h,022h,022h,042h,020h,005h,020h,002h,002h,042h,052h,052h,004h,000h	; af30  .SP""B . ..BRR..
	defb 000h,003h,052h,054h,054h,020h,025h,054h,040h,022h,050h,050h,052h,020h,052h,000h	; af40  ..RTT %T@"PPR R.
	defb 000h,002h,050h,002h,020h,004h,042h,005h,000h,042h,022h,020h,044h,025h,054h,000h	; af50  ..P. .B..B" D%T.
	defb 000h,000h,025h,020h,025h,020h,050h,024h,020h,002h,020h,002h,045h,024h,005h,000h	; af60  ..% % P$ . .E$..
	defb 000h,025h,022h,032h,035h,020h,044h,005h,022h,022h,025h,044h,020h,025h,052h,000h	; af70  .%"25 D.""%D %R.
	defb 000h,045h,045h,025h,045h,054h,044h,044h,054h,020h,004h,054h,042h,005h,050h,000h	; af80  .EE%ETDDT .TB.P.
	defb 000h,044h,044h,004h,040h,004h,040h,040h,020h,022h,052h,000h,002h,044h,025h,000h	; af90  .DD.@.@@ "R..D%.
	defb 000h,040h,005h,024h,045h,042h,025h,022h,042h,004h,054h,004h,052h,052h,000h,000h	; afa0  .@.$EB%"B.T.RR..
	defb 000h,045h,042h,002h,040h,040h,054h,054h,002h,058h,020h,040h,054h,024h,052h,000h	; afb0  .EB.@@TT.X @T$R.
	defb 000h,052h,052h,020h,045h,040h,002h,050h,040h,004h,042h,044h,040h,042h,054h,000h	; afc0  .RR E@.P@.BD@BT.
	defb 000h,050h,022h,025h,022h,022h,022h,022h,025h,022h,022h,052h,054h,002h,052h,000h	; afd0  .P"%""""%""RT.R.
	defb 000h,025h,000h,032h,000h,002h,020h,002h,005h,052h,044h,000h,052h,054h,052h,000h	; afe0  .%.2.. ..RD.RTR.
	defb 000h,005h,052h,000h,052h,020h,022h,052h,000h,029h,020h,025h,050h,052h,050h,000h	; aff0  ..R.R "R.) %PRP.
	defb 000h,022h,022h,022h,022h,000h,000h,000h,000h,040h,000h,040h,000h,020h,002h,000h	; b000  .""""....@.@. ..
	defb 000h,022h,022h,002h,040h,044h,044h,004h,025h,002h,022h,002h,032h,022h,052h,000h	; b010  ."".@DD.%.".2"R.
	defb 000h,022h,022h,052h,000h,000h,000h,028h,025h,075h,050h,055h,022h,022h,052h,000h	; b020  .""R...(%uPU""R.
	defb 000h,022h,022h,002h,005h,000h,025h,020h,035h,000h,000h,050h,022h,022h,052h,000h	; b030  .""...% 5..P""R.
	defb 000h,022h,022h,022h,052h,022h,022h,022h,035h,050h,000h,000h,002h,050h,052h,000h	; b040  ."""R"""5P...PR.
	defb 000h,022h,040h,004h,055h,020h,022h,022h,035h,000h,002h,000h,002h,055h,052h,000h	; b050  ."@.U ""5....UR.
	defb 000h,000h,045h,000h,000h,005h,020h,002h,035h,000h,000h,000h,050h,052h,052h,000h	; b060  ..E... .5...PRR.
	defb 000h,000h,000h,050h,000h,000h,000h,000h,035h,000h,000h,000h,025h,052h,052h,000h	; b070  ...P....5...%RR.
	defb 000h,025h,000h,005h,000h,000h,022h,022h,035h,022h,022h,022h,022h,000h,052h,000h	; b080  .%....""5"""".R.
	defb 000h,025h,022h,022h,022h,022h,020h,022h,035h,033h,033h,033h,033h,020h,052h,000h	; b090  .%"""" "53333 R.
	defb 000h,025h,022h,092h,000h,020h,020h,022h,025h,002h,040h,044h,004h,000h,057h,000h	; b0a0  .%"..  "%.@D..W.
	defb 000h,005h,004h,030h,033h,002h,020h,022h,005h,002h,005h,000h,020h,020h,052h,000h	; b0b0  ...03. "....  R.
	defb 000h,025h,000h,005h,000h,000h,020h,002h,000h,002h,045h,000h,020h,025h,052h,000h	; b0c0  .%.... ...E. %R.
	defb 000h,025h,050h,052h,000h,052h,020h,002h,000h,000h,000h,050h,000h,025h,052h,000h	; b0d0  .%PR.R ....P.%R.
	defb 000h,025h,022h,052h,022h,022h,000h,000h,040h,000h,050h,022h,000h,005h,000h,000h	; b0e0  .%"R""..@.P"....
	defb 000h,085h,022h,022h,022h,022h,022h,022h,000h,022h,052h,000h,000h,025h,022h,000h	; b0f0  ..""""""."R..%".
	defb 000h,000h,000h,000h,022h,022h,022h,022h,022h,000h,000h,000h,000h,009h,000h,000h	; b100  ....""""".......
	defb 000h,022h,022h,052h,000h,000h,000h,000h,000h,025h,022h,022h,025h,022h,000h,000h	; b110  .""R.....%""%"..
	defb 000h,022h,022h,052h,022h,022h,020h,022h,052h,022h,020h,020h,025h,027h,000h,000h	; b120  .""R"" "R"  %'..
	defb 000h,022h,022h,052h,002h,020h,027h,002h,052h,020h,027h,027h,025h,022h,000h,000h	; b130  .""R. '.R ''%"..
	defb 000h,022h,022h,052h,052h,022h,022h,072h,052h,002h,020h,000h,005h,000h,000h,000h	; b140  .""RR""rR. .....
	defb 000h,022h,022h,052h,052h,002h,020h,002h,052h,022h,022h,022h,025h,022h,000h,000h	; b150  .""RR. .R"""%"..
	defb 000h,002h,000h,052h,052h,052h,022h,022h,053h,022h,022h,022h,025h,027h,000h,000h	; b160  ...RRR""S"""%'..
	defb 000h,002h,000h,052h,052h,052h,002h,000h,052h,022h,027h,007h,025h,020h,000h,000h	; b170  ...RRR..R"'.% ..
	defb 000h,072h,077h,052h,052h,052h,052h,072h,052h,022h,020h,020h,025h,022h,000h,000h	; b180  .rwRRRRrR"  %"..
	defb 000h,002h,000h,052h,052h,052h,052h,002h,052h,022h,020h,000h,005h,000h,000h,000h	; b190  ...RRRR.R" .....
	defb 000h,002h,000h,052h,052h,052h,002h,022h,052h,022h,020h,022h,025h,022h,000h,000h	; b1a0  ...RRR."R" "%"..
	defb 000h,002h,000h,052h,052h,002h,022h,022h,052h,020h,000h,020h,025h,020h,000h,000h	; b1b0  ...RR.""R . % ..
	defb 000h,002h,000h,052h,002h,022h,022h,022h,052h,002h,022h,020h,025h,022h,000h,000h	; b1c0  ...R."""R." %"..
	defb 000h,002h,000h,052h,022h,022h,022h,022h,052h,022h,000h,020h,025h,027h,000h,000h	; b1d0  ...R""""R". %'..
	defb 000h,022h,022h,052h,022h,022h,022h,022h,052h,000h,052h,020h,025h,020h,000h,000h	; b1e0  .""R""""R.R % ..
	defb 000h,082h,088h,052h,000h,020h,022h,022h,052h,002h,052h,020h,025h,022h,000h,000h	; b1f0  ...R. ""R.R %"..
	defb 000h,009h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h	; b200  ................
	defb 000h,025h,022h,022h,022h,032h,033h,033h,033h,033h,023h,022h,022h,022h,052h,000h	; b210  .%"""23333#"""R.
	defb 000h,025h,000h,000h,000h,052h,044h,044h,044h,044h,025h,000h,000h,000h,052h,000h	; b220  .%...RDDDD%...R.
	defb 000h,025h,050h,032h,033h,052h,000h,007h,070h,000h,025h,033h,023h,005h,052h,000h	; b230  .%P23R..p.%3#.R.
	defb 000h,025h,050h,002h,000h,050h,000h,000h,000h,000h,005h,000h,020h,005h,052h,000h	; b240  .%P..P...... .R.
	defb 000h,025h,050h,002h,000h,050h,000h,000h,000h,000h,005h,000h,020h,005h,052h,000h	; b250  .%P..P...... .R.
	defb 000h,025h,050h,002h,025h,032h,033h,033h,033h,033h,033h,053h,020h,005h,052h,000h	; b260  .%P.%233333S .R.
	defb 000h,025h,050h,002h,025h,000h,044h,040h,004h,044h,000h,052h,020h,005h,052h,000h	; b270  .%P.%.D@.D.R .R.
	defb 000h,025h,050h,002h,025h,070h,000h,005h,050h,000h,007h,052h,020h,005h,052h,000h	; b280  .%P.%p..P..R .R.
	defb 000h,025h,050h,002h,025h,000h,000h,055h,055h,000h,000h,052h,020h,005h,052h,000h	; b290  .%P.%..UU..R .R.
	defb 000h,025h,050h,002h,025h,050h,022h,022h,022h,022h,005h,052h,020h,005h,052h,000h	; b2a0  .%P.%P"""".R .R.
	defb 000h,025h,050h,002h,025h,050h,002h,070h,007h,020h,005h,052h,020h,005h,052h,000h	; b2b0  .%P.%P.p. .R .R.
	defb 000h,025h,058h,002h,025h,058h,002h,027h,052h,028h,005h,052h,020h,005h,052h,000h	; b2c0  .%X.%X.'R(.R .R.
	defb 000h,025h,050h,002h,025h,050h,002h,020h,052h,020h,005h,052h,020h,005h,052h,000h	; b2d0  .%P.%P. R .R .R.
	defb 000h,025h,050h,002h,005h,022h,022h,020h,052h,022h,025h,052h,020h,005h,052h,000h	; b2e0  .%P.."" R"%R .R.
	defb 000h,006h,052h,020h,022h,022h,022h,022h,022h,022h,025h,022h,022h,005h,000h,000h	; b2f0  ..R """"""%""...
	defb 000h,033h,033h,033h,033h,033h,050h,005h,030h,033h,033h,033h,033h,003h,033h,000h	; b300  .33333P.03333.3.
	defb 000h,009h,040h,000h,050h,005h,035h,053h,050h,005h,000h,044h,004h,053h,030h,000h	; b310  ..@.P.5SP..D.S0.
	defb 000h,035h,003h,022h,035h,053h,033h,033h,035h,053h,022h,030h,053h,053h,030h,000h	; b320  .5."5S335S"0SS0.
	defb 000h,035h,050h,022h,007h,053h,044h,035h,035h,080h,022h,005h,053h,003h,005h,000h	; b330  .5P".SD55.".S...
	defb 000h,035h,033h,033h,033h,003h,000h,035h,030h,033h,033h,033h,033h,003h,050h,000h	; b340  .5333..503333.P.
	defb 000h,045h,044h,000h,000h,043h,025h,030h,005h,033h,003h,005h,022h,022h,052h,000h	; b350  .ED..C%0.3..""R.
	defb 000h,003h,000h,052h,034h,003h,020h,035h,025h,030h,020h,025h,000h,020h,052h,000h	; b360  ...R4. 5%0 %. R.
	defb 000h,033h,054h,002h,000h,043h,025h,030h,025h,002h,022h,025h,052h,022h,052h,000h	; b370  .3T..C%0%."%R"R.
	defb 000h,003h,070h,052h,034h,003h,027h,035h,025h,000h,044h,025h,052h,000h,052h,000h	; b380  ..pR4.'5%.D%R.R.
	defb 000h,003h,030h,003h,000h,053h,052h,030h,025h,025h,000h,000h,022h,052h,050h,000h	; b390  ..0..SR0%%.."RP.
	defb 000h,003h,030h,050h,044h,033h,033h,033h,025h,020h,022h,005h,002h,050h,052h,000h	; b3a0  ..0PD333% "..PR.
	defb 000h,003h,030h,044h,085h,003h,000h,040h,025h,000h,025h,005h,002h,000h,025h,000h	; b3b0  ..0D...@%.%...%.
	defb 000h,033h,033h,033h,033h,003h,050h,002h,033h,007h,005h,020h,002h,025h,020h,000h	; b3c0  .3333.P.3.. .% .
	defb 000h,033h,030h,003h,033h,000h,004h,052h,033h,000h,025h,020h,022h,052h,002h,000h	; b3d0  .30.3..R3.% "R..
	defb 000h,033h,030h,003h,033h,025h,020h,002h,033h,020h,022h,025h,082h,072h,052h,000h	; b3e0  .30.3% .3 "%.rR.
	defb 000h,033h,033h,033h,033h,027h,025h,002h,033h,000h,000h,025h,022h,022h,022h,000h	; b3f0  .3333'%.3..%""".
	defb 000h,042h,042h,042h,042h,042h,042h,042h,042h,042h,042h,042h,042h,042h,042h,000h	; b400  .BBBBBBBBBBBBBB.
	defb 000h,052h,022h,022h,033h,023h,022h,022h,022h,022h,022h,032h,033h,022h,022h,000h	; b410  .R""3#"""""23"".
	defb 000h,050h,022h,032h,000h,030h,022h,052h,022h,025h,022h,003h,000h,023h,052h,000h	; b420  .P"2.0"R"%"..#R.
	defb 000h,025h,032h,000h,000h,000h,030h,022h,022h,022h,003h,000h,000h,000h,023h,000h	; b430  .%2...0"""....#.
	defb 000h,025h,003h,000h,000h,000h,000h,023h,000h,032h,000h,000h,000h,000h,030h,000h	; b440  .%.....#.2....0.
	defb 000h,005h,002h,000h,000h,000h,000h,002h,052h,002h,090h,000h,000h,000h,028h,000h	; b450  ........R.....(.
	defb 000h,025h,020h,022h,000h,000h,032h,032h,052h,020h,032h,025h,002h,020h,022h,000h	; b460  .% "..22R 2%. ".
	defb 000h,025h,004h,020h,052h,052h,030h,000h,022h,052h,002h,005h,020h,000h,022h,000h	; b470  .%. RR0."R.. .".
	defb 000h,025h,022h,025h,050h,052h,020h,005h,000h,052h,020h,032h,025h,002h,020h,000h	; b480  .%"%PR ..R 2%. .
	defb 000h,005h,020h,005h,020h,050h,020h,022h,025h,022h,053h,002h,005h,020h,000h,000h	; b490  .. . P "%"S.. ..
	defb 000h,005h,022h,025h,002h,050h,020h,022h,020h,020h,052h,020h,032h,025h,002h,000h	; b4a0  .."%.P "  R 2%..
	defb 000h,005h,000h,020h,005h,020h,025h,022h,055h,000h,022h,053h,002h,005h,020h,000h	; b4b0  ... . %"U."S.. .
	defb 000h,020h,050h,022h,002h,020h,025h,022h,055h,022h,020h,052h,020h,022h,025h,000h	; b4c0  . P". %"U" R "%.
	defb 000h,002h,050h,020h,070h,020h,025h,022h,005h,052h,002h,022h,053h,000h,027h,000h	; b4d0  ..P p %".R."S.'.
	defb 000h,022h,000h,005h,000h,020h,025h,020h,025h,052h,072h,022h,052h,020h,022h,000h	; b4e0  ."... % %Rr"R ".
	defb 000h,022h,002h,022h,022h,020h,005h,022h,025h,052h,002h,022h,022h,022h,022h,000h	; b4f0  ."."" ."%R."""".
	defb 000h,029h,000h,020h,000h,020h,000h,020h,000h,020h,000h,020h,000h,020h,007h,000h	; b500  .). . . . . . ..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b510  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b520  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b530  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,022h,025h,027h,025h,028h,025h,020h,025h,028h,025h,022h,005h,000h	; b540  .%%"%'%(% %(%"..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b550  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,027h,025h,022h,025h,020h,025h,022h,025h,022h,025h,020h,005h,000h	; b560  .%%'%"% %"%"% ..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b570  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,020h,025h,028h,025h,022h,025h,027h,025h,022h,025h,027h,005h,000h	; b580  .%% %(%"%'%"%'..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b590  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,022h,025h,020h,025h,022h,025h,028h,025h,020h,025h,022h,005h,000h	; b5a0  .%%"% %"%(% %"..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b5b0  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,020h,025h,022h,025h,027h,025h,022h,025h,027h,025h,028h,005h,000h	; b5c0  .%% %"%'%"%'%(..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b5d0  .%%"%"%"%"%"%"..
	defb 000h,025h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,022h,005h,000h	; b5e0  .%%"%"%"%"%"%"..
	defb 000h,005h,025h,072h,025h,070h,025h,072h,025h,070h,025h,072h,025h,007h,005h,000h	; b5f0  ..%r%p%r%p%r%...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,009h,000h	; b600  ................
	defb 000h,025h,022h,022h,020h,002h,022h,022h,022h,020h,002h,022h,022h,022h,022h,000h	; b610  .%"" .""" ."""".
	defb 000h,045h,044h,044h,040h,004h,044h,044h,044h,040h,004h,044h,044h,044h,004h,000h	; b620  .EDD@.DDD@.DDD..
	defb 000h,002h,000h,060h,082h,020h,006h,000h,060h,082h,020h,006h,000h,000h,052h,000h	; b630  ...`. ..`. ...R.
	defb 000h,000h,044h,060h,022h,022h,006h,044h,060h,022h,022h,006h,044h,000h,052h,000h	; b640  ..D`"".D`"".D.R.
	defb 000h,020h,080h,062h,027h,072h,026h,080h,062h,027h,072h,026h,080h,002h,052h,000h	; b650  . .b'r&.b'r&..R.
	defb 000h,030h,033h,063h,033h,033h,036h,033h,063h,033h,033h,036h,033h,003h,052h,000h	; b660  .03c3363c3363.R.
	defb 000h,000h,022h,067h,002h,020h,076h,022h,067h,002h,020h,076h,022h,000h,052h,000h	; b670  .."g. v"g. v".R.
	defb 000h,020h,020h,062h,022h,022h,026h,022h,062h,022h,022h,026h,002h,002h,052h,000h	; b680  .  b""&"b""&..R.
	defb 000h,020h,000h,062h,027h,072h,026h,000h,062h,027h,072h,026h,000h,002h,052h,000h	; b690  . .b'r&.b'r&..R.
	defb 000h,020h,072h,062h,022h,022h,026h,022h,062h,022h,022h,026h,027h,002h,052h,000h	; b6a0  . rb""&"b""&'.R.
	defb 000h,000h,000h,060h,040h,004h,076h,044h,067h,040h,004h,006h,000h,000h,052h,000h	; b6b0  ...`@.vDg@....R.
	defb 000h,022h,002h,062h,002h,020h,026h,000h,062h,002h,020h,026h,000h,022h,052h,000h	; b6c0  .".b. &.b. &."R.
	defb 000h,007h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,027h,050h,000h	; b6d0  .."""""""""".'P.
	defb 000h,020h,022h,040h,000h,000h,000h,000h,000h,000h,000h,004h,022h,000h,050h,000h	; b6e0  . "@........".P.
	defb 000h,022h,000h,005h,033h,033h,033h,033h,033h,033h,033h,000h,000h,000h,050h,000h	; b6f0  ."..3333333...P.
	defb 000h,022h,022h,002h,022h,022h,022h,002h,000h,022h,022h,022h,022h,022h,022h,000h	; b700  ."".""".."""""".
	defb 000h,029h,008h,052h,000h,000h,028h,002h,052h,082h,000h,000h,020h,000h,028h,000h	; b710  .).R..(.R... .(.
	defb 000h,000h,002h,020h,052h,002h,022h,002h,052h,020h,020h,025h,002h,000h,002h,000h	; b720  ... R.".R  %....
	defb 000h,005h,020h,000h,052h,020h,000h,000h,000h,000h,002h,025h,000h,002h,020h,000h	; b730  .. .R .....%.. .
	defb 000h,025h,000h,000h,050h,000h,002h,070h,000h,025h,000h,005h,020h,020h,000h,000h	; b740  .%..P..p.%..  ..
	defb 000h,005h,002h,020h,050h,002h,020h,000h,050h,002h,020h,005h,002h,000h,002h,000h	; b750  ... P. .P. .....
	defb 000h,006h,020h,060h,054h,000h,002h,004h,054h,020h,000h,045h,000h,044h,000h,000h	; b760  .. `T...T .E.D..
	defb 000h,025h,000h,002h,020h,020h,000h,002h,020h,000h,002h,002h,005h,002h,020h,000h	; b770  .%..  .. ..... .
	defb 000h,025h,002h,020h,000h,000h,002h,024h,024h,000h,000h,000h,052h,020h,000h,000h	; b780  .%. ...$$...R ..
	defb 000h,025h,000h,000h,025h,000h,000h,000h,020h,000h,000h,002h,020h,005h,002h,000h	; b790  .%..%... ... ...
	defb 000h,045h,027h,050h,002h,020h,050h,002h,002h,000h,052h,020h,000h,052h,000h,000h	; b7a0  .E'P. P...R .R..
	defb 000h,005h,000h,025h,000h,002h,025h,020h,000h,002h,020h,005h,002h,020h,005h,000h	; b7b0  ...%..% .. .. ..
	defb 000h,005h,050h,002h,020h,050h,002h,020h,050h,020h,000h,052h,020h,000h,052h,000h	; b7c0  ..P. P. P .R .R.
	defb 000h,002h,025h,000h,002h,025h,000h,002h,020h,005h,002h,020h,005h,070h,050h,000h	; b7d0  ..%..%.. .. .pP.
	defb 000h,052h,000h,020h,050h,002h,000h,070h,000h,052h,020h,000h,052h,020h,050h,000h	; b7e0  .R. P..p.R .R P.
	defb 000h,052h,002h,002h,005h,000h,005h,022h,022h,022h,005h,002h,020h,005h,025h,000h	; b7f0  .R.....""".. .%.
	defb 000h,023h,022h,022h,029h,008h,020h,022h,022h,022h,022h,022h,022h,022h,032h,000h	; b800  .#""). """""""2.
	defb 000h,043h,044h,044h,025h,005h,020h,022h,022h,022h,022h,022h,022h,022h,032h,000h	; b810  .CDD%. """""""2.
	defb 000h,003h,022h,022h,022h,005h,040h,004h,044h,040h,024h,002h,002h,002h,000h,000h	; b820  ..""".@.D@$.....
	defb 000h,003h,030h,033h,033h,033h,003h,003h,003h,053h,003h,040h,040h,020h,052h,000h	; b830  ..0333...S.@@ R.
	defb 000h,023h,042h,000h,000h,044h,003h,033h,003h,050h,002h,002h,002h,022h,052h,000h	; b840  .#B..D.3.P..."R.
	defb 000h,003h,002h,072h,052h,022h,003h,002h,002h,025h,020h,020h,020h,000h,050h,000h	; b850  ...rR"...%   .P.
	defb 000h,003h,020h,020h,052h,022h,003h,040h,020h,005h,002h,002h,002h,052h,050h,000h	; b860  ..  R".@ ....RP.
	defb 000h,023h,002h,004h,052h,022h,033h,003h,023h,025h,020h,020h,020h,020h,005h,000h	; b870  .#..R"3.#%    ..
	defb 000h,003h,002h,000h,053h,022h,003h,000h,004h,020h,022h,022h,022h,022h,005h,000h	; b880  ....S"... """"..
	defb 000h,003h,022h,022h,052h,002h,000h,002h,052h,022h,020h,040h,040h,020h,052h,000h	; b890  ..""R...R" @@ R.
	defb 000h,003h,020h,022h,050h,020h,002h,023h,052h,042h,044h,025h,002h,002h,052h,000h	; b8a0  .. "P .#RBD%..R.
	defb 000h,003h,000h,022h,005h,030h,020h,002h,050h,022h,020h,005h,022h,020h,050h,000h	; b8b0  ...".0 .P" ." P.
	defb 000h,003h,033h,030h,033h,033h,020h,052h,033h,023h,022h,033h,003h,002h,052h,000h	; b8c0  ..3033 R3#"3..R.
	defb 000h,003h,003h,004h,000h,004h,000h,050h,000h,004h,000h,004h,023h,020h,053h,000h	; b8d0  .......P....# S.
	defb 000h,003h,033h,032h,033h,032h,033h,032h,033h,032h,033h,052h,023h,020h,053h,000h	; b8e0  ..323232323R# S.
	defb 000h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,033h,033h,033h,000h	; b8f0  ...........P333.
	defb 000h,002h,022h,022h,022h,020h,022h,022h,022h,022h,022h,022h,022h,002h,002h,000h	; b900  ..""" """""""...
	defb 000h,052h,022h,022h,022h,020h,022h,022h,022h,022h,022h,022h,022h,052h,042h,000h	; b910  .R""" """""""RB.
	defb 000h,052h,022h,022h,022h,070h,000h,000h,000h,070h,020h,022h,022h,052h,052h,000h	; b920  .R"""p...p ""RR.
	defb 000h,052h,022h,022h,022h,022h,022h,022h,022h,022h,020h,022h,022h,052h,052h,000h	; b930  .R"""""""" ""RR.
	defb 000h,052h,000h,000h,000h,040h,080h,080h,080h,040h,000h,000h,000h,050h,052h,000h	; b940  .R...@...@...PR.
	defb 000h,052h,022h,022h,022h,002h,002h,052h,002h,002h,022h,022h,022h,052h,052h,000h	; b950  .R"""..R.."""RR.
	defb 000h,052h,022h,022h,000h,000h,020h,020h,020h,000h,000h,020h,022h,052h,052h,000h	; b960  .R""..   .. "RR.
	defb 000h,050h,002h,000h,000h,022h,002h,002h,002h,022h,002h,000h,000h,052h,050h,000h	; b970  .P..."..."...RP.
	defb 000h,050h,000h,000h,022h,022h,020h,020h,020h,020h,022h,002h,009h,050h,050h,000h	; b980  .P..""    "..PP.
	defb 000h,000h,052h,002h,022h,002h,002h,002h,002h,002h,022h,002h,052h,002h,050h,000h	; b990  ..R.".....".R.P.
	defb 000h,050h,044h,005h,022h,020h,020h,020h,020h,020h,020h,002h,045h,054h,050h,000h	; b9a0  .PD."      .ETP.
	defb 000h,050h,040h,007h,022h,000h,002h,002h,002h,002h,020h,002h,047h,050h,050h,000h	; b9b0  .P@."..... .GPP.
	defb 000h,047h,003h,002h,033h,033h,023h,020h,020h,033h,033h,002h,002h,043h,057h,000h	; b9c0  .G..33#  33..CW.
	defb 000h,005h,002h,000h,002h,002h,002h,002h,002h,002h,002h,002h,000h,002h,025h,000h	; b9d0  ..............%.
	defb 000h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,022h,000h	; b9e0  .R...........P".
	defb 000h,022h,022h,022h,022h,022h,002h,022h,002h,022h,022h,022h,022h,022h,022h,000h	; b9f0  ."""""."."""""".
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba00  ................
	defb 000h,050h,002h,023h,022h,022h,022h,022h,022h,022h,033h,033h,033h,053h,000h,000h	; ba10  .P.#""""""333S..
	defb 000h,050h,022h,052h,002h,020h,020h,020h,020h,032h,033h,080h,000h,053h,000h,000h	; ba20  .P"R.    23..S..
	defb 000h,050h,020h,022h,022h,022h,020h,020h,020h,033h,033h,033h,003h,053h,000h,000h	; ba30  .P """   333.S..
	defb 000h,050h,022h,092h,000h,000h,044h,044h,004h,080h,088h,000h,000h,053h,000h,000h	; ba40  .P"...DD.....S..
	defb 000h,050h,002h,022h,022h,000h,000h,000h,000h,022h,022h,022h,022h,052h,000h,000h	; ba50  .P.""....""""R..
	defb 000h,050h,072h,022h,022h,020h,022h,022h,022h,022h,022h,022h,027h,052h,000h,000h	; ba60  .Pr"" """"""'R..
	defb 000h,050h,002h,002h,020h,000h,000h,000h,044h,044h,000h,000h,020h,052h,000h,000h	; ba70  .P.. ...DD.. R..
	defb 000h,050h,022h,022h,022h,022h,022h,002h,000h,000h,000h,020h,022h,052h,000h,000h	; ba80  .P""""".... "R..
	defb 000h,050h,002h,000h,022h,007h,022h,022h,022h,022h,022h,000h,000h,052h,000h,000h	; ba90  .P.."."""""..R..
	defb 000h,050h,023h,007h,020h,002h,000h,000h,000h,020h,022h,022h,002h,052h,000h,000h	; baa0  .P#. .... "".R..
	defb 000h,050h,022h,022h,025h,032h,033h,033h,033h,000h,000h,000h,000h,052h,000h,000h	; bab0  .P""%2333....R..
	defb 000h,050h,022h,022h,025h,033h,003h,000h,000h,040h,007h,020h,022h,052h,000h,000h	; bac0  .P""%3...@. "R..
	defb 000h,050h,000h,000h,000h,000h,000h,000h,000h,000h,020h,022h,000h,052h,000h,000h	; bad0  .P........ ".R..
	defb 000h,000h,000h,000h,000h,000h,030h,033h,033h,033h,023h,000h,025h,052h,000h,000h	; bae0  ......0333#.%R..
	defb 000h,000h,022h,022h,022h,022h,032h,033h,033h,033h,023h,022h,022h,050h,000h,000h	; baf0  ..""""2333#""P..
	defb 000h,000h,004h,024h,000h,000h,022h,020h,008h,000h,002h,000h,040h,000h,000h,000h	; bb00  ...$.." ....@...
	defb 000h,025h,020h,020h,025h,000h,020h,005h,022h,002h,022h,025h,002h,002h,052h,000h	; bb10  .%  %. ."."%..R.
	defb 000h,025h,002h,002h,025h,000h,020h,052h,082h,077h,020h,025h,002h,022h,052h,000h	; bb20  .%..%. R.w %."R.
	defb 000h,025h,020h,050h,002h,052h,002h,052h,022h,022h,020h,025h,002h,000h,053h,000h	; bb30  .% P.R.R"" %..S.
	defb 000h,025h,002h,052h,072h,052h,022h,050h,009h,000h,000h,025h,002h,072h,053h,000h	; bb40  .%.RrR"P...%.rS.
	defb 000h,025h,020h,020h,022h,020h,025h,002h,033h,033h,020h,025h,002h,002h,053h,000h	; bb50  .%  " %.33 %..S.
	defb 000h,025h,022h,022h,022h,005h,052h,022h,022h,022h,002h,022h,002h,000h,053h,000h	; bb60  .%""".R"""."..S.
	defb 000h,025h,022h,022h,022h,022h,027h,005h,022h,000h,000h,000h,000h,033h,053h,000h	; bb70  .%""""'."....3S.
	defb 000h,055h,000h,000h,005h,022h,002h,005h,022h,020h,022h,022h,002h,003h,055h,000h	; bb80  .U...".." ""..U.
	defb 000h,025h,002h,022h,052h,022h,022h,022h,002h,020h,020h,020h,000h,053h,000h,000h	; bb90  .%."R""".   .S..
	defb 000h,025h,075h,025h,050h,022h,022h,022h,072h,020h,022h,022h,002h,003h,052h,000h	; bba0  .%u%P"""r ""..R.
	defb 000h,025h,000h,020h,050h,044h,004h,054h,020h,050h,027h,020h,000h,022h,005h,000h	; bbb0  .%. PD.T P' ."..
	defb 000h,025h,050h,000h,050h,000h,000h,000h,025h,020h,005h,000h,004h,053h,020h,000h	; bbc0  .%P.P...% ...S .
	defb 000h,005h,050h,000h,005h,000h,050h,000h,025h,004h,000h,000h,000h,003h,052h,000h	; bbd0  ..P...P.%.....R.
	defb 000h,025h,050h,020h,000h,025h,000h,005h,000h,020h,030h,033h,033h,023h,005h,000h	; bbe0  .%P .%... 033#..
	defb 000h,025h,025h,025h,022h,022h,022h,022h,022h,022h,022h,022h,022h,052h,027h,000h	; bbf0  .%%%"""""""""R'.
	defb 000h,000h,044h,000h,000h,000h,030h,000h,004h,003h,000h,000h,000h,040h,034h,000h	; bc00  ..D...0......@4.
	defb 000h,050h,022h,062h,002h,052h,062h,025h,026h,056h,023h,033h,033h,062h,032h,000h	; bc10  .P"b.Rb%&V#33b2.
	defb 000h,050h,000h,020h,000h,052h,033h,005h,002h,050h,003h,000h,000h,000h,000h,000h	; bc20  .P. .R3..P......
	defb 000h,025h,000h,000h,072h,050h,020h,025h,028h,054h,053h,022h,002h,002h,002h,000h	; bc30  .%..rP %(TS"....
	defb 000h,005h,000h,000h,027h,020h,025h,005h,002h,022h,022h,025h,022h,020h,000h,000h	; bc40  ....' %..""%" ..
	defb 000h,005h,000h,002h,000h,090h,025h,005h,080h,002h,002h,052h,022h,042h,002h,000h	; bc50  ......%....R"B..
	defb 000h,005h,052h,000h,022h,020h,025h,005h,002h,022h,020h,052h,022h,022h,000h,000h	; bc60  ..R." %.." R""..
	defb 000h,022h,052h,000h,030h,033h,033h,005h,020h,005h,052h,052h,022h,022h,002h,000h	; bc70  ."R.033. .RR""..
	defb 000h,044h,054h,044h,004h,000h,022h,032h,003h,025h,020h,050h,000h,070h,000h,000h	; bc80  .DTD.."2.% P.p..
	defb 000h,022h,052h,020h,052h,000h,022h,045h,080h,002h,002h,050h,042h,044h,024h,000h	; bc90  ."R R."E...PBD$.
	defb 000h,025h,050h,002h,050h,000h,050h,005h,002h,022h,002h,002h,022h,022h,022h,000h	; bca0  .%P.P.P.."..""".
	defb 000h,005h,052h,052h,032h,030h,025h,005h,020h,000h,000h,000h,000h,000h,000h,000h	; bcb0  ..RR20%. .......
	defb 000h,025h,022h,050h,030h,033h,020h,022h,005h,052h,022h,022h,022h,070h,052h,000h	; bcc0  .%"P03 ".R"""pR.
	defb 000h,005h,000h,005h,000h,000h,002h,005h,020h,002h,022h,022h,052h,000h,052h,000h	; bcd0  ........ .""R.R.
	defb 000h,005h,050h,000h,025h,005h,020h,000h,052h,002h,022h,022h,022h,022h,052h,000h	; bce0  ..P.%. .R.""""R.
	defb 000h,052h,000h,000h,000h,000h,020h,022h,022h,002h,000h,000h,000h,000h,050h,000h	; bcf0  .R.... "".....P.
	defb 000h,049h,000h,007h,070h,000h,047h,044h,044h,084h,074h,050h,004h,000h,000h,000h	; bd00  .I..p.GDD.tP....
	defb 000h,045h,022h,024h,042h,022h,004h,022h,022h,024h,044h,054h,020h,042h,004h,000h	; bd10  .E"$B".""$DT B..
	defb 000h,050h,042h,045h,054h,044h,025h,088h,028h,022h,002h,050h,007h,082h,002h,000h	; bd20  .PBETD%.(".P....
	defb 000h,026h,002h,002h,020h,000h,022h,022h,022h,002h,020h,000h,000h,020h,000h,000h	; bd30  .&.. .""". .. ..
	defb 000h,006h,002h,020h,000h,002h,020h,000h,002h,020h,000h,002h,020h,002h,000h,000h	; bd40  ... .. .. .. ...
	defb 000h,005h,020h,000h,002h,020h,000h,002h,020h,000h,002h,020h,000h,002h,000h,000h	; bd50  .. .. .. .. ....
	defb 000h,050h,000h,002h,020h,000h,002h,020h,000h,002h,020h,000h,002h,020h,000h,000h	; bd60  .P.. .. .. .. ..
	defb 000h,000h,005h,020h,000h,002h,020h,000h,002h,020h,000h,002h,020h,000h,002h,000h	; bd70  ... .. .. .. ...
	defb 000h,000h,050h,000h,002h,020h,000h,002h,020h,000h,002h,020h,000h,002h,070h,000h	; bd80  ..P.. .. .. ..p.
	defb 000h,060h,000h,005h,020h,000h,002h,020h,000h,002h,020h,000h,002h,020h,000h,000h	; bd90  .`.. .. .. .. ..
	defb 000h,006h,006h,006h,000h,004h,044h,040h,004h,000h,000h,002h,020h,000h,002h,000h	; bda0  ......D@.... ...
	defb 000h,005h,060h,000h,020h,070h,000h,007h,070h,052h,004h,020h,000h,002h,000h,000h	; bdb0  ..`. p..pR. ....
	defb 000h,050h,000h,000h,020h,022h,022h,022h,022h,052h,050h,002h,052h,020h,000h,000h	; bdc0  .P.. """"RP.R ..
	defb 000h,000h,005h,020h,022h,074h,044h,044h,044h,054h,050h,052h,052h,020h,000h,000h	; bdd0  ... "tDDDTPRR ..
	defb 000h,000h,050h,000h,040h,047h,044h,044h,044h,044h,054h,000h,020h,005h,002h,000h	; bde0  ..P.@GDDDDT. ...
	defb 000h,000h,000h,000h,020h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdf0  .... ...........
	defb 000h,000h,090h,000h,040h,004h,000h,000h,000h,000h,000h,000h,000h,050h,004h,000h	; be00  ....@........P..
	defb 000h,022h,022h,025h,045h,024h,047h,047h,047h,047h,047h,047h,047h,057h,007h,000h	; be10  .""%E$GGGGGGGW..
	defb 000h,072h,052h,072h,044h,025h,075h,075h,075h,075h,075h,075h,075h,075h,052h,000h	; be20  .rRrD%uuuuuuuuR.
	defb 000h,052h,072h,052h,052h,022h,022h,022h,022h,022h,022h,022h,022h,022h,052h,000h	; be30  .RrRR"""""""""R.
	defb 000h,072h,052h,042h,052h,077h,047h,054h,072h,044h,044h,044h,044h,044h,054h,000h	; be40  .rRBRwGTrDDDDDT.
	defb 000h,052h,072h,052h,052h,022h,047h,054h,022h,022h,022h,022h,022h,022h,052h,000h	; be50  .RrRR"GT""""""R.
	defb 000h,072h,052h,042h,052h,022h,025h,052h,077h,047h,054h,072h,044h,044h,054h,000h	; be60  .rRBR"%RwGTrDDT.
	defb 000h,052h,072h,052h,052h,022h,022h,052h,022h,047h,054h,022h,022h,022h,052h,000h	; be70  .RrRR""R"GT"""R.
	defb 000h,072h,052h,042h,052h,072h,055h,055h,022h,025h,052h,077h,047h,054h,052h,000h	; be80  .rRBRrUU"%RwGTR.
	defb 000h,052h,072h,072h,077h,057h,022h,022h,022h,022h,052h,022h,047h,054h,052h,000h	; be90  .RrrwW""""R"GTR.
	defb 000h,072h,052h,022h,072h,072h,055h,055h,055h,055h,055h,022h,025h,052h,052h,000h	; bea0  .rR"rrUUUUU"%RR.
	defb 000h,052h,022h,042h,027h,022h,022h,022h,022h,022h,022h,022h,022h,052h,052h,000h	; beb0  .R"B'""""""""RR.
	defb 000h,022h,055h,074h,074h,074h,074h,074h,074h,074h,074h,074h,074h,054h,052h,000h	; bec0  ."UttttttttttTR.
	defb 000h,044h,025h,072h,022h,025h,022h,025h,022h,025h,022h,025h,022h,025h,052h,000h	; bed0  .D%r"%"%"%"%"%R.
	defb 000h,005h,040h,040h,000h,050h,000h,050h,000h,050h,000h,050h,000h,050h,050h,000h	; bee0  ..@@.P.P.P.P.PP.
	defb 000h,025h,072h,082h,002h,005h,000h,005h,000h,005h,000h,005h,000h,005h,050h,000h	; bef0  .%r...........P.
	defb 000h,020h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; bf00  . """"""""""""".
	defb 000h,065h,056h,066h,066h,066h,046h,045h,046h,056h,066h,060h,046h,044h,054h,000h	; bf10  .eVfffFEFVf`FDT.
	defb 000h,025h,052h,005h,000h,020h,002h,005h,040h,022h,005h,020h,020h,022h,052h,000h	; bf20  .%R.. ..@".  "R.
	defb 000h,022h,022h,005h,000h,022h,002h,005h,025h,020h,052h,020h,022h,022h,052h,000h	; bf30  ."".."..% R ""R.
	defb 000h,002h,020h,005h,000h,022h,002h,055h,020h,000h,022h,020h,000h,000h,052h,000h	; bf40  .. ..".U ." ..R.
	defb 000h,000h,027h,005h,000h,022h,002h,050h,020h,070h,022h,000h,070h,000h,052h,000h	; bf50  ..'..".P p".p.R.
	defb 000h,042h,024h,045h,004h,079h,052h,050h,025h,044h,022h,044h,044h,054h,052h,000h	; bf60  .B$E.yRP%D"DDTR.
	defb 000h,020h,002h,005h,000h,002h,002h,000h,025h,000h,022h,000h,000h,000h,052h,000h	; bf70  . ......%."...R.
	defb 000h,000h,020h,005h,020h,070h,020h,000h,025h,070h,022h,000h,000h,000h,052h,000h	; bf80  .. . p .%p"...R.
	defb 000h,045h,024h,005h,024h,044h,024h,004h,025h,044h,022h,040h,044h,000h,052h,000h	; bf90  .E$.$D$.%D"@D.R.
	defb 000h,002h,020h,025h,028h,000h,020h,020h,025h,000h,022h,000h,000h,070h,052h,000h	; bfa0  .. %(.  %."..pR.
	defb 000h,007h,020h,025h,028h,000h,020h,028h,025h,000h,022h,000h,000h,000h,052h,000h	; bfb0  .. %(. (%."...R.
	defb 000h,002h,020h,005h,002h,000h,000h,002h,005h,002h,002h,000h,020h,020h,050h,000h	; bfc0  .. .........  P.
	defb 000h,020h,002h,005h,002h,000h,000h,042h,045h,025h,000h,004h,000h,002h,005h,000h	; bfd0  . .....BE%......
	defb 000h,000h,000h,045h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h,000h	; bfe0  ...E.........P..
	defb 000h,004h,040h,040h,000h,000h,000h,040h,040h,000h,000h,000h,000h,000h,005h,000h	; bff0  ..@@...@@.......
