.text

update_enemy:
	addi	sp, sp, -4
	sw	ra, 0(sp)

	# ATUALIZA O INIMIGO 1 (Se enemy_ativo == 1)
	la	t0, enemy_ativo		# Carrega o endereco da variavel
	lw	t1, 0(t0)		# (1 = vivo, 0 = morto)
	beqz	t1, update_enemy_done	# Se for 0 (morto), sai da rotina

	# Carrega posicao e velocidade atuais da RAM para registradores salvos
	la	t2, enemy_x		# Endereco de enemy_x
	lw	s9, 0(t2)		# s9 = X atual do inimigo
	la	t3, enemy_y		# Endereco de enemy_y
	lw	s10, 0(t3)		# s10 = Y atual do inimigo
	la	t4, enemy_dx		# Endereco de enemy_dx
	lw	s11, 0(t4)		# s11 = velocidade horizontal (+2 ou -2)

	# Apaga o inimigo na posicao antiga pintando de branco
	mv	a0, s9			# X antigo
	mv	a1, s10			# Y antigo
	li	a2, ENEMY_W		# Largura (16 px)
	li	a3, ENEMY_H		# Altura (16 px)
	li	a4, COR_BRANCO		# Cor do fundo - ALTERAR DEPOIS QUE COLOCAR PLANO DE FUNDO !!!!!!!!!!!!!!!!!!!!!!
	jal	draw_rect

	# Calcula nova posicao X e teste paredes laterais
	add	s9, s9, s11			# X_novo = X_atual + velocidade (dx)
	blez	s9, enemy_bounce_right		# Se X <= 0 (bateu na esquerda), rebate para direita
	li	t0, ENEMY_MAX_X			# Limite direito (320 da tela - 16 do inimigo)
	bge	s9, t0, enemy_bounce_left 	# Se X >= 304 (bateu na direita), rebate para esquerda
	j	draw_enemy			# Se nao bateu em nenhuma borda, vai desenhar

enemy_bounce_right:
	li	s9, ENEMY_MIN_X		# Trava X na borda esquerda (0)
	li	s11, ENEMY_SPEED	# Inverte velocidade para +2 (anda para direita)
	j	draw_enemy

enemy_bounce_left:
	li	s9, ENEMY_MAX_X		# Trava X na borda direita (304)
	li	s11, -ENEMY_SPEED	# Inverte velocidade para -2 (anda para esquerda)

draw_enemy:
	# Salva os valores atualizados de volta na memoria RAM
	la	t2, enemy_x
	sw	s9, 0(t2)		# Grava o novo X na RAM
	la	t4, enemy_dx
	sw	s11, 0(t4)		# Grava a nova direcao (dx) na RAM

	# Desenha o quadrado vermelho do inimigo na nova posicao
	mv	a0, s9			# X novo
	mv	a1, s10			# Y atual
	li	a2, ENEMY_W		# Largura (16 px)
	li	a3, ENEMY_H		# Altura (16 px)
	li	a4, COR_VERMELHO	# Cor vermelha (0x07)
	jal	draw_rect
# --------------------------------------------------------------------------------
	la	t0, invuln_timer	# carrega o timer de invencibilidade no registrador
	lw	t1, 0(t0)		# le o endereço em t0 guarda em t1 (o 0 e o deslocamento em bytes)
	beqz	t1, check_player_hit	# Se timer = 0 jogador pode tomar dano
	
	# Se ainda esta imune, diminui 1 frame do timer e pula colisao
	addi	t1, t1, -1
	sw	t1, 0(t0)
	j	update_enemy_done
	
check_player_hit:
	# Teste de colisao entre inimigo e jogador
	addi	t2, s9, ENEMY_W
	ble	t2, s0, update_enemy_done	# Inimigo totalmente a esquerda do jogador
	addi	t2, s0, PLAYER_W
	bge	s9, t2, update_enemy_done	# Inimigo totalmente a direita do jogador
	addi	t2, s10, ENEMY_H
	ble	t2, s1, update_enemy_done	# Inimigo totalmente acima do jogador
	addi	t2, s1, PLAYER_H
	bge	s10, t2, update_enemy_done	# Inimigo totalmente abaixo do jogador

	# Se houve colisao jogador perde 1 vida
	la	t0, player_hp
	lw	t1, 0(t0)
	addi	t1, t1, -1
	sw	t1, 0(t0)
    jal SFX_HIT

	# Ativa 30 frames de invencibilidade
	la	t2, invuln_timer
	li	t3, PLAYER_INVULN_TIME
	sw	t3, 0(t2)

	# Atualiza os coracoes na HUD
	jal	draw_hud

	# Verifica se as vidas chegaram a 0 (Game Over)
	la	t0, player_hp
	lw	t1, 0(t0)
	blez	t1, game_over

update_enemy_done:
	lw	ra, 0(sp)
	addi	sp, sp, 4
	ret