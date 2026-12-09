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
	li	t0, 105				# i (atira cima)
	beq	s2, t0, shoot_up
	li	t0, 107				# k (atira baixo)
	beq	s2, t0, shoot_down
	li	t0, 106				# j (atira esquerda)
	beq	s2, t0, shoot_left
	li	t0, 108				# l (atira direita)
	beq	s2, t0, shoot_right

	# Como a tecla (s2) nao era I, J, K ou L, o jogador vai se mover ou ficar parado.
	mv	a0, s0			# X atual do jogador
	mv	a1, s1			# Y atual do jogador
	li	a2, 16			# Largura (16 px)
	li	a3, 16			# Altura (16 px)
	li	a4, COR_BRANCO		# Pinta com a cor do fundo para apagar o rastro
	jal	draw_rect

	# Descobre para qual direcao mover (comparando s2 com o codigo ASCII)
	li	t0, 119			# ASCII 119 = w (cima)
	beq	s2, t0, move_up

	li	t0, 115			# ASCII 115 = s (baixo)
	beq	s2, t0, move_down

	li	t0, 97			# ASCII 97 = a (esquerda)
	beq	s2, t0, move_left

	li	t0, 100			# ASCII 100 = d (direita)
	beq	s2, t0, move_right

	# Se apertou qualquer outra tecla invalida, nao altera (s0, s1) e apenas redesenha
	j	redraw_player

# Logica de Disparo
shoot_up:
	bnez	s3, redraw_player		# So atira se nao houver tiro ativo
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, 6			# Centro X do jogador
	addi	s5, s1, -4			# Logo acima do jogador
	li	s6, 0
	li	s7, -6
	j	redraw_player

shoot_down:
	bnez	s3, redraw_player
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, 6
	addi	s5, s1, 16			# abaixo do jogador
	li	s6, 0
	li	s7, 6
	j	redraw_player

shoot_left:
	bnez	s3, redraw_player
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, -4			# a esquerda
	addi	s5, s1, 6
	li	s6, -6
	li	s7, 0
	j	redraw_player

shoot_right:
	bnez	s3, redraw_player
	li	s3, 1
    jal SFX_SHOOT
	addi	s4, s0, 16			# a direita
	addi	s5, s1, 6
	li	s6, 6
	li	s7, 0
	j	redraw_player

# Logica de movimento
move_up:
	addi	s1, s1, -4
	li	t0, 32
	bge	s1, t0, redraw_player
	li	s1, 32
	j	redraw_player

move_down:
	addi	s1, s1, 4
	li	t0, 224
	ble	s1, t0, redraw_player
	li	s1, 224
	j	redraw_player

move_left:
	addi	s0, s0, -4
	bge	s0, zero, redraw_player
	li	s0, 0
	j	redraw_player

move_right:
	addi	s0, s0, 4
	li	t0, 304
	ble	s0, t0, redraw_player
	li	s0, 304

redraw_player:
	mv	a0, s0
	mv	a1, s1
	li	a2, 16
	li	a3, 16
	li	a4, COR_PRETO
	jal	draw_rect

update_player_done:
	lw	ra, 0(sp)
	addi	sp, sp, 4
	ret

# rotinas auxiliares de hud

draw_hud:
	addi	sp, sp, -4		# Abre espaco de 4 bytes na pilha
	sw	ra, 0(sp)		# Salva o valor atual de ra nesse espaco
	
	# Fundo preto do HUD x=0, y=0, 320x32
	li	a0, 0
	li	a1, 0
	li	a2, 320
	li	a3, 32
	li	a4, COR_PRETO
	jal	draw_rect
	
	# Le quantidade atual de vidas
	la	t0, player_hp
	lw	t1, 0(t0)
	blez	t1, hud_done		# se 0 vidas, não desenha nenhum coração
	
	# coracao 1 x=10, y=10, 12x12, vermelho
	li	a0, 10
	li	a1, 10
	li	a2, 12
	li	a3, 12
	li	a4, COR_VERMELHO
	jal	draw_rect
	
	la	t0, player_hp
	lw	t1, 0(t0)
	li	t2, 2
	blt	t1, t2, hud_done	# Se tem menos de 2 vidas para aqui

	# Coracao 2 x=28, y=10, 12x12, vermelho
	li	a0, 28
	li	a1, 10
	li	a2, 12
	li	a3, 12
	li	a4, COR_VERMELHO
	jal	draw_rect

	la	t0, player_hp
	lw	t1, 0(t0)
	li	t2, 3
	blt	t1, t2, hud_done	# Se tem menos de 3 vidas para aqui

	# Coracao 3 (x=46, y=10, 12x12, vermelho)
	li	a0, 46
	li	a1, 10
	li	a2, 12
	li	a3, 12
	li	a4, COR_VERMELHO
	jal	draw_rect

hud_done:
	lw	ra, 0(sp)		# Restaura endereco de ra (return adress) original da pilha
	addi	sp, sp, 4		# fecha os 4 bytes
	ret				# volta o game_loop
