.include "constants.s"

.text
.globl main

main:
	# 1. Inicializa cenario estatico (uma unica vez)
	li	a0, COR_BRANCO
	jal	clear_screen

	# Barra superior da HUD (y=0 ate y=31)
	li	a0, 0
	li	a1, 0
	li	a2, 320
	li	a3, 32
	li	a4, COR_PRETO
	jal	draw_rect

	# 2. Posicao inicial do jogador (s0 = x, s1 = y)
	li	s0, 152
	li	s1, 120

	# Desenha jogador pela primeira vez
	mv	a0, s0
	mv	a1, s1
	li	a2, 16
	li	a3, 16
	li	a4, COR_PRETO
	jal	draw_rect

# ==============================================================================
# GAME LOOP PRINCIPAL
# ==============================================================================
game_loop:
	jal	read_key		# Retorna tecla em a0 (ou 0 se nada apertado)
	beqz	a0, game_loop		# Se nenhuma tecla, continua verificando

	# Salva tecla lida em s2 antes de chamar draw_rect
	mv	s2, a0

	# Apaga posicao antiga pintando de branco
	mv	a0, s0
	mv	a1, s1
	li	a2, 16
	li	a3, 16
	li	a4, COR_BRANCO
	jal	draw_rect

	# Verifica qual tecla foi pressionada (ASCII minusculo)
	li	t0, 119			# 'w' (cima)
	beq	s2, t0, move_up

	li	t0, 115			# 's' (baixo)
	beq	s2, t0, move_down

	li	t0, 97			# 'a' (esquerda)
	beq	s2, t0, move_left

	li	t0, 100			# 'd' (direita)
	beq	s2, t0, move_right

	j	redraw_player		# Outra tecla: apenas redesenha no mesmo lugar

move_up:
	addi	s1, s1, -4
	li	t0, 32			# Limite superior (logo abaixo da HUD)
	bge	s1, t0, redraw_player
	li	s1, 32
	j	redraw_player

move_down:
	addi	s1, s1, 4
	li	t0, 224			# Limite inferior (240 - 16 de altura)
	ble	s1, t0, redraw_player
	li	s1, 224
	j	redraw_player

move_left:
	addi	s0, s0, -4
	bge	s0, zero, redraw_player	# Limite esquerdo (x = 0)
	li	s0, 0
	j	redraw_player

move_right:
	addi	s0, s0, 4
	li	t0, 304			# Limite direito (320 - 16 de largura)
	ble	s0, t0, redraw_player
	li	s0, 304

redraw_player:
	# Desenha jogador na nova posicao
	mv	a0, s0
	mv	a1, s1
	li	a2, 16
	li	a3, 16
	li	a4, COR_PRETO
	jal	draw_rect

	j	game_loop

.include "engine/display.s"
.include "engine/input.s"