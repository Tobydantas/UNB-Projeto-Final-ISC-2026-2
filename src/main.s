.include "constants.s"

.data # Reserva espaços na memória

# ESTATISTICAS INIMIGO 1

enemy_ativo:	.word 1			# 1 = vivo, 0 = morto
enemy_x:	.word ENEMY_START_X	# Posicao X inicial
enemy_y:	.word ENEMY_START_Y	# Posicao Y inicial
enemy_dx:	.word ENEMY_START_DX	# Velocidade horizontal (+2 direita, -2 esquerda)

# ESTATISTICAS PLAYER

player_hp:	.word PLAYER_START_HP	# O jogador começa com três vidas
invuln_timer:	.word 0			# Tempo de invencibilidade após receber dano, 0 = pode receber dano

.text
.globl main

main:
	# 1. Inicializa cenario estatico
	li	a0, COR_BRANCO
	jal	clear_screen

	# Carrega a barra superior da HUD (Atualizado com a vida do personagem)
	jal	draw_hud

	# 2. Posicao inicial do jogador (s0 = x, s1 = y)
	li	s0, PLAYER_START_X
	li	s1, PLAYER_START_Y

	# Estado inicial do Tiro (s3 = ativo: 0=nao, 1=sim)
	li	s3, 0

	# Guarda tempo inicial do frame em s8
	li	a7, 30
	ecall
	mv	s8, a0

	# Desenha jogador inicial
	mv	a0, s0
	mv	a1, s1
	li	a2, PLAYER_W
	li	a3, PLAYER_H
	li	a4, COR_PRETO
	jal	draw_rect
    jal music_init

	# LOOP PRINCIPAL (Com controle de tempo - 30ms por frame)
game_loop:
	# Verifica se ja passaram 30ms desde o ultimo frame
	li	a7, 30
	ecall
	sub	t0, a0, s8
	li	t1, FRAME_TIME
	blt	t0, t1, game_loop
	mv	s8, a0			# Atualiza tempo do frame atual

	# 3. ATUALIZA O INIMIGO 1 (gameplay/enemies.s)
	jal	update_enemy

	# 4. ATUALIZA O TIRO (gameplay/projectiles.s)
	jal	update_shot

	# 5. LEITURA DO TECLADO E JOGADOR (gameplay/player.s)
	jal	update_player
    jal music_update

	j	game_loop

# game_over: Pinta a tela de vermelho escuro e encerra o programa
game_over:
	li	a0, COR_VERMELHO
	jal	clear_screen
	li	a7, 10
	ecall

.include "engine/display.s"
.include "engine/input.s"
.include "gameplay/enemies.s"
.include "gameplay/projectiles.s"
.include "gameplay/player.s"
.include "data/sounds.s"
.include "engine/audio.s"
.include "data/sprites.s"