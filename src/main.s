.include "constants.s"

.text
.globl main

main:
	# 1. Inicializa cenario estatico
	li	a0, COR_BRANCO
	jal	clear_screen

	# Barra superior da HUD (y=0 ate y=31)
	li	a0, 0
	li	a1, 0
	li	a2, 320
	li	a3, 32
	li	a4, COR_PRETO
	jal	draw_rect

	# 2. Posição inicial do jogador (s0 = x, s1 = y)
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


	#ATUALIZA O TIRO (Se: s3 == 1)
	
	beqz	s3, check_input

	# apaga tiro na posicao antiga
	mv	a0, s4
	mv	a1, s5
	li	a2, 4
	li	a3, 4
	li	a4, COR_BRANCO	# SUBSTITUIR QUANDO COLOCAR UM SPRITE DE FUNDO SE NÃO VAI FICAR UM BRANCO NO CENÁRIO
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

	# Desenha o  tiro na nova posicao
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
	li	t0, 105				# 'i' (atira cima)
	beq	s2, t0, shoot_up
	li	t0, 107				# 'k' (atira baixo)
	beq	s2, t0, shoot_down
	li	t0, 106				# 'j' (atira esquerda)
	beq	s2, t0, shoot_left
	li	t0, 108				# 'l' (atira direita)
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

.include "engine/display.s"
.include "engine/input.s"