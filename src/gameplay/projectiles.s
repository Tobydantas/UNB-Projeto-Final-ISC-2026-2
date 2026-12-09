.text

update_shot:
	addi	sp, sp, -4
	sw	ra, 0(sp)

	# ATUALIZA O TIRO (Se: s3 == 1)
	beqz	s3, update_shot_done

	# apaga tiro na posicao antiga
	mv	a0, s4
	mv	a1, s5
	li	a2, SHOT_W
	li	a3, SHOT_H
	li	a4, COR_BRANCO	# SUBSTITUIR QUANDO COLOCAR UM SPRITE DE FUNDO SE NÃO VAI FICAR UM BRANCO NO CENARIO
	jal	draw_rect

	# Movimenta o tiro
	add	s4, s4, s6
	add	s5, s5, s7

	# Checagem de colisao do tiro
	blt	s4, zero, destroy_shot		# Parede esquerda (x < 0)
	li	t0, SHOT_MAX_X
	bgt	s4, t0, destroy_shot		# Parede direita (x > 316)
	li	t0, SHOT_MIN_Y
	blt	s5, t0, destroy_shot		# HUD superior (y < 32)
	li	t0, SHOT_MAX_Y
	bgt	s5, t0, destroy_shot		# Parede inferior (y > 236)

	# COLISAO TIRO (s4, s5, 4x4) VS INIMIGO (enemy_x, enemy_y, 16x16)
	la	t0, enemy_ativo		# Carrega endereco de enemy_ativo
	lw	t1, 0(t0)		# Le se o inimigo esta vivo (1) ou morto (0)
	beqz	t1, draw_shot		# Se ja morreu, nao testa colisao; so desenha o tiro

	# Le as coordenadas atuais do inimigo na RAM
	la	t2, enemy_x
	lw	t3, 0(t2)		# t3 = X do inimigo
	la	t4, enemy_y
	lw	t5, 0(t4)		# t5 = Y do inimigo

	# Teste AABB (elimina os 4 casos em que os retangulos NAO se tocam):
	addi	t6, s4, SHOT_W		# t6 = borda direita do tiro (tiro.x + 4)
	ble	t6, t3, draw_shot	# Se borda direita do tiro <= esquerda do inimigo: nao bateu

	addi	t6, t3, ENEMY_W		# t6 = borda direita do inimigo (enemy.x + 16)
	bge	s4, t6, draw_shot	# Se esquerda do tiro >= direita do inimigo: nao bateu

	addi	t6, s5, SHOT_H		# t6 = base do tiro (tiro.y + 4)
	ble	t6, t5, draw_shot	# Se base do tiro <= topo do inimigo: nao bateu

	addi	t6, t5, ENEMY_H		# t6 = base do inimigo (enemy.y + 16)
	bge	s5, t6, draw_shot	# Se topo do tiro >= base do inimigo: nao bateu

	# SE PASSOU PELOS 4 TESTES ACIMA, HOUVE IMPACTO!
	la	t0, enemy_ativo
	sw	zero, 0(t0)		# Grava 0 em enemy_ativo (marca inimigo como morto)
    jal SFX_DEATH1

	# Apaga o inimigo da tela pintando ele de branco
	mv	a0, t3			# X do inimigo
	mv	a1, t5			# Y do inimigo
	li	a2, ENEMY_W		# Largura (16 px)
	li	a3, ENEMY_H		# Altura (16 px)
	li	a4, COR_BRANCO		# Cor do fundo
	jal	draw_rect

	j	destroy_shot		# Pula para destroy_shot para apagar o tiro tambem

draw_shot:
	# Se nao bateu no inimigo, desenha o tiro preto na nova posicao
	mv	a0, s4
	mv	a1, s5
	li	a2, SHOT_W
	li	a3, SHOT_H
	li	a4, COR_PRETO
	jal	draw_rect
	j	update_shot_done

destroy_shot:
	li	s3, 0				# Desativa o tiro

update_shot_done:
	lw	ra, 0(sp)
	addi	sp, sp, 4
	ret