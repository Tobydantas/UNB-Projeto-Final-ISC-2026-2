.include "constants.s"

.data # Reserva espaços na memória

# ESTATISTICAS INIMIGO 1

enemy_ativo:	.word 1		# 1 = vivo, 0 = morto
enemy_x:	.word 152	# Posicao X inicial
enemy_y:	.word 60	# Posicao Y inicial
enemy_dx:	.word 2		# Velocidade horizontal (+2 direita, -2 esquerda)

# ESTATISTICAS PLAYER

player_hp: .word 3		# O jogador começa com três vidas
invuln_timer: .word 0		# Tempo de invencibilidade após receber dano, 0 = pode receber dano

.text
.globl main

main:
	# 1. Inicializa cenario estatico
	li	a0, COR_BRANCO
	jal	clear_screen

	# Carrega a barra superior da HUD (Atualizado com a vida do personagem)
	
	jal draw_hud

	# 2. Posicao inicial do jogador (s0 = x, s1 = y)
	li	s0, 152
	li	s1, 120

	# Estado inicial do Tiro (s3 = ativo: 0=nao, 1=sim)
	li	s3, 0

	# Guarda tempo inicial do frame em s8
	li	a7, 30
	ecall
	mv	s8, a0

	# Desenha jogador inicial
	mv	a0, s0
	mv	a1, s1
	li	a2, 16
	li	a3, 16
	li	a4, COR_PRETO
	jal	draw_rect

	# LOOP PRINCIPAL (Com controle de tempo - 30ms por frame)
game_loop:
	# Verifica se ja passaram 30ms desde o ultimo frame
	li	a7, 30
	ecall
	sub	t0, a0, s8
	li	t1, 30
	blt	t0, t1, game_loop
	mv	s8, a0			# Atualiza tempo do frame atual

	# 3. ATUALIZA O INIMIGO 1 (Se enemy_ativo == 1)
	
	la	t0, enemy_ativo		# Carrega o endereco da variavel
	lw	t1, 0(t0)		# (1 = vivo, 0 = morto)
	beqz	t1, update_shot		# Se for 0 (morto), pula direto para o tiro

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
	li	a2, 16			# Largura (16 px)
	li	a3, 16			# Altura (16 px)
	li	a4, COR_BRANCO		# Cor do fundo - ALTERAR DEPOIS QUE COLOCAR PLANO DE FUNDO !!!!!!!!!!!!!!!!!!!!!!
	jal	draw_rect

	# Calcula nova posicao X e teste paredes laterais
	add	s9, s9, s11			# X_novo = X_atual + velocidade (dx)
	blez	s9, enemy_bounce_right		# Se X <= 0 (bateu na esquerda), rebate para direita
	li	t0, 304				# Limite direito (320 da tela - 16 do inimigo)
	bge	s9, t0, enemy_bounce_left 	# Se X >= 304 (bateu na direita), rebate para esquerda
	j	draw_enemy			# Se nao bateu em nenhuma borda, vai desenhar

enemy_bounce_right:
	li	s9, 0			# Trava X na borda esquerda (0)
	li	s11, 2			# Inverte velocidade para +2 (anda para direita)
	j	draw_enemy

enemy_bounce_left:
	li	s9, 304			# Trava X na borda direita (304)
	li	s11, -2			# Inverte velocidade para -2 (anda para esquerda)

draw_enemy:
	# Salva os valores atualizados de volta na memoria RAM
	
	la	t2, enemy_x
	sw	s9, 0(t2)		# Grava o novo X na RAM
	la	t4, enemy_dx
	sw	s11, 0(t4)		# Grava a nova direcao (dx) na RAM

	# Desenha o quadrado vermelho do inimigo na nova posicao
	mv	a0, s9			# X novo
	mv	a1, s10			# Y atual
	li	a2, 16			# Largura (16 px)
	li	a3, 16			# Altura (16 px)
	li	a4, COR_VERMELHO	# Cor vermelha (0x07)
	jal	draw_rect
# --------------------------------------------------------------------------------
	la t0, invuln_timer	#carrega o timer de invencibilidade no registrador
	lw t1, 0(t0)		# le o endereço em t0 guarda em t1 (o 0 e o deslocamento em bytes)
	beqz t1, check_player_hit	# Se timer = 0 jogador pode tomar dano
	
	# Se ainda esta imune, diminui 1 frame do timer e pula colisao
	addi t1, t1, -1
	sw t1, 0(t0)
	j update_shot
	
	check_player_hit:
	
	# Teste de colisao entre inimigo e jogador
	addi	t2, s9, 16
	ble	t2, s0, update_shot	# Inimigo totalmente a esquerda do jogador
	addi	t2, s0, 16
	bge	s9, t2, update_shot	# Inimigo totalmente a direita do jogador
	addi	t2, s10, 16
	ble	t2, s1, update_shot	# Inimigo totalmente acima do jogador
	addi	t2, s1, 16
	bge	s10, t2, update_shot	# Inimigo totalmente abaixo do jogador

	# Se houve colisao jogador perde 1 vida
	la	t0, player_hp
	lw	t1, 0(t0)
	addi	t1, t1, -1
	sw	t1, 0(t0)

	# Ativa 30 frames de invencibilidade
	la	t2, invuln_timer
	li	t3, 30
	sw	t3, 0(t2)

	# Atualiza os coracoes na HUD
	jal	draw_hud

	# Verifica se as vidas chegaram a 0 (Game Over)
	la	t0, player_hp
	lw	t1, 0(t0)
	blez	t1, game_over


update_shot:				# Rotulo de destino caso o inimigo ja esteja morto

	#ATUALIZA O TIRO (Se: s3 == 1)
	
	beqz	s3, check_input

	# apaga tiro na posicao antiga
	mv	a0, s4
	mv	a1, s5
	li	a2, 4
	li	a3, 4
	li	a4, COR_BRANCO	# SUBSTITUIR QUANDO COLOCAR UM SPRITE DE FUNDO SE NÃO VAI FICAR UM BRANCO NO CENARIO
	jal	draw_rect

	# Movimenta o tiro
	add	s4, s4, s6
	add	s5, s5, s7

	# Checagem de colisao do tiro
	blt	s4, zero, destroy_shot		# Parede esquerda (x < 0)
	li	t0, 316
	bgt	s4, t0, destroy_shot		# Parede direita (x > 316)
	li	t0, 32
	blt	s5, t0, destroy_shot		# HUD superior (y < 32)
	li	t0, 236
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
	addi	t6, s4, 4		# t6 = borda direita do tiro (tiro.x + 4)
	ble	t6, t3, draw_shot	# Se borda direita do tiro <= esquerda do inimigo: nao bateu

	addi	t6, t3, 16		# t6 = borda direita do inimigo (enemy.x + 16)
	bge	s4, t6, draw_shot	# Se esquerda do tiro >= direita do inimigo: nao bateu

	addi	t6, s5, 4		# t6 = base do tiro (tiro.y + 4)
	ble	t6, t5, draw_shot	# Se base do tiro <= topo do inimigo: nao bateu

	addi	t6, t5, 16		# t6 = base do inimigo (enemy.y + 16)
	bge	s5, t6, draw_shot	# Se topo do tiro >= base do inimigo: nao bateu

	# SE PASSOU PELOS 4 TESTES ACIMA, HOUVE IMPACTO!
	la	t0, enemy_ativo
	sw	zero, 0(t0)		# Grava 0 em enemy_ativo (marca inimigo como morto)

	# Apaga o inimigo da tela pintando ele de branco
	mv	a0, t3			# X do inimigo
	mv	a1, t5			# Y do inimigo
	li	a2, 16			# Largura (16 px)
	li	a3, 16			# Altura (16 px)
	li	a4, COR_BRANCO		# Cor do fundo
	jal	draw_rect

	j	destroy_shot		# Pula para destroy_shot para apagar o tiro tambem

draw_shot:
	# Se nao bateu no inimigo, desenha o tiro preto na nova posicao
	mv	a0, s4
	mv	a1, s5
	li	a2, 4
	li	a3, 4
	li	a4, COR_PRETO
	jal	draw_rect
	j	check_input

destroy_shot:
	li	s3, 0				# Desativa o tiro


	# LEITURA DO TECLADO (Movimento WASD + Tiro IJKL)
check_input:
	jal	read_key
	beqz	a0, game_loop			# Se nada foi apertad proximo frame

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
	addi	s4, s0, 6			# Centro X do jogador
	addi	s5, s1, -4			# Logo acima do jogador
	li	s6, 0
	li	s7, -6
	j	redraw_player

shoot_down:
	bnez	s3, redraw_player
	li	s3, 1
	addi	s4, s0, 6
	addi	s5, s1, 16			# abaixo do jogador
	li	s6, 0
	li	s7, 6
	j	redraw_player

shoot_left:
	bnez	s3, redraw_player
	li	s3, 1
	addi	s4, s0, -4			# a esquerda
	addi	s5, s1, 6
	li	s6, -6
	li	s7, 0
	j	redraw_player

shoot_right:
	bnez	s3, redraw_player
	li	s3, 1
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

	j	game_loop
	
# rotinas auxiliares de hud e de game over

draw_hud:
	addi	sp, sp, -4		# Abre espaco de 4 bytes na pilha
	sw	ra, 0(sp)		# Salva o valor atual de ra nesse espaco
	
	# Fundo preto do HUD x=0, y=0, 320x32
	
	li a0, 0
	li a1, 0
	li a2, 320
	li a3, 32
	li a4, COR_PRETO
	jal draw_rect
	
	# Le quantidade atual de vidas
	la t0, player_hp
	lw t1, 0(t0)
	blez t1, hud_done	# se 0 vidas, não desenha nenhum coração
	
	# coracao 1 x=10, y=10, 12x12, vermelho
	li a0, 10
	li a1, 10
	li a2, 12
	li a3, 12
	li a4, COR_VERMELHO
	jal draw_rect
	
	la t0, player_hp
	lw t1, 0(t0)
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

# game_over: Pinta a tela de vermelho escuro e encerra o programa
game_over:
	li	a0, COR_VERMELHO
	jal	clear_screen
	li	a7, 10
	ecall


.include "engine/display.s"
.include "engine/input.s"