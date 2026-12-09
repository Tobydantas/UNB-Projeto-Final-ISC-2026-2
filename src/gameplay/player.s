.text

update_player:
	addi	sp, sp, -4
	sw	ra, 0(sp)

	# LEITURA DO TECLADO (Movimento WASD + Tiro IJKL)
check_input:
	jal	read_key
	beqz	a0, update_player_done		# Se nada foi apertado proximo frame

	mv	s2, a0				# Salva tecla lida em s2

	# Checagem teclas de tiro (i=105, k=107, j=106, l=108)
	li	t0, KEY_I			# i (atira cima)
	beq	s2, t0, shoot_up
	li	t0, KEY_K			# k (atira baixo)
	beq	s2, t0, shoot_down
	li	t0, KEY_J			# j (atira esquerda)
	beq	s2, t0, shoot_left
	li	t0, KEY_L			# l (atira direita)
	beq	s2, t0, shoot_right

	# Como a tecla (s2) nao era I, J, K ou L, o jogador vai se mover ou ficar parado.
	mv	a0, s0			# X atual do jogador
	mv	a1, s1			# Y atual do jogador
	li	a2, PLAYER_W		# Largura (16 px)
	li	a3, PLAYER_H		# Altura (16 px)
	li	a4, COR_BRANCO		# Pinta com a cor do fundo para apagar o rastro
	jal	draw_rect

	# Descobre para qual direcao mover (comparando s2 com o codigo ASCII)
	li	t0, KEY_W		# ASCII 119 = w (cima)
	beq	s2, t0, move_up

	li	t0, KEY_S		# ASCII 115 = s (baixo)
	beq	s2, t0, move_down

	li	t0, KEY_A		# ASCII 97 = a (esquerda)
	beq	s2, t0, move_left

	li	t0, KEY_D		# ASCII 100 = d (direita)
	beq	s2, t0, move_right

	# Se apertou qualquer outra tecla invalida, nao altera (s0, s1) e apenas redesenha
	j	redraw_player

# Logica de Disparo
shoot_up:
	bnez	s3, redraw_player		# So atira se nao houver tiro ativo
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, SHOT_OFFSET_CENTER	# Centro X do jogador
	addi	s5, s1, -SHOT_OFFSET_FRONT	# Logo acima do jogador
	li	s6, 0
	li	s7, -SHOT_SPEED
	j	redraw_player

shoot_down:
	bnez	s3, redraw_player
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, SHOT_OFFSET_CENTER
	addi	s5, s1, PLAYER_H		# abaixo do jogador
	li	s6, 0
	li	s7, SHOT_SPEED
	j	redraw_player

shoot_left:
	bnez	s3, redraw_player
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, -SHOT_OFFSET_FRONT	# a esquerda
	addi	s5, s1, SHOT_OFFSET_CENTER
	li	s6, -SHOT_SPEED
	li	s7, 0
	j	redraw_player

shoot_right:
	bnez	s3, redraw_player
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, PLAYER_W		# a direita
	addi	s5, s1, SHOT_OFFSET_CENTER
	li	s6, SHOT_SPEED
	li	s7, 0
	j	redraw_player

# Logica de movimento
move_up:
	addi	s1, s1, -PLAYER_SPEED
	li	t0, PLAYER_MIN_Y
	bge	s1, t0, redraw_player
	li	s1, PLAYER_MIN_Y
	j	redraw_player

move_down:
	addi	s1, s1, PLAYER_SPEED
	li	t0, PLAYER_MAX_Y
	ble	s1, t0, redraw_player
	li	s1, PLAYER_MAX_Y
	j	redraw_player

move_left:
	addi	s0, s0, -PLAYER_SPEED
	bge	s0, zero, redraw_player
	li	s0, PLAYER_MIN_X
	j	redraw_player

move_right:
	addi	s0, s0, PLAYER_SPEED
	li	t0, PLAYER_MAX_X
	ble	s0, t0, redraw_player
	li	s0, PLAYER_MAX_X

redraw_player:
	mv	a0, s0
	mv	a1, s1
	li	a2, PLAYER_W
	li	a3, PLAYER_H
	li	a4, COR_PRETO
	jal	draw_rect

update_player_done:
	lw	ra, 0(sp)
	addi	sp, sp, 4
	ret

# rotinas auxiliares de hud

# rotinas auxiliares de hud

draw_hud:
	addi	sp, sp, -4		# Abre espaco de 4 bytes na pilha
	sw	ra, 0(sp)		# Salva o valor atual de ra nesse espaco
	
	# Fundo preto do HUD x=0, y=0, 320x32
	li	a0, HUD_X
	li	a1, HUD_Y
	li	a2, HUD_W
	li	a3, HUD_H
	li	a4, COR_PRETO
	jal	draw_rect
	
	# Le quantidade atual de vidas
	la	t0, player_hp
	lw	t1, 0(t0)
	blez	t1, hud_done		# se 0 vidas, não desenha nenhum coração
	
	# coracao 1 x=10, y=10, 12x12
	li	a0, HEART_1_X
	li	a1, HEART_Y
	li	a2, HEART_W
	li	a3, HEART_H
	la	a4, sprite_heart
	jal	draw_sprite
	
	la	t0, player_hp
	lw	t1, 0(t0)
	li	t2, 2
	blt	t1, t2, hud_done	# Se tem menos de 2 vidas para aqui

	# Coracao 2 x=28, y=10, 12x12
	li	a0, HEART_2_X
	li	a1, HEART_Y
	li	a2, HEART_W
	li	a3, HEART_H
	la	a4, sprite_heart
	jal	draw_sprite

	la	t0, player_hp
	lw	t1, 0(t0)
	li	t2, 3
	blt	t1, t2, hud_done	# Se tem menos de 3 vidas para aqui

	# Coracao 3 (x=46, y=10, 12x12)
	li	a0, HEART_3_X
	li	a1, HEART_Y
	li	a2, HEART_W
	li	a3, HEART_H
	la	a4, sprite_heart
	jal	draw_sprite

hud_done:
	lw	ra, 0(sp)		# Restaura endereco de ra (return adress) original da pilha
	addi	sp, sp, 4		# fecha os 4 bytes
	ret				# volta o game_loop

