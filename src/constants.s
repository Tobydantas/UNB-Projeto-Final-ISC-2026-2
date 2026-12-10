# Este arquivo nomeia valores fixos para nomes legíveis, visando facilitar a leitura do código

# Endereços de hardware MMIO

.eqv VGA_BASE		0xFF000000	# Endereço inicial do Bitmap Display, é o pixel 1 do display

.eqv KB_CTRL		0xFF200000	# Registrador de controle do teclado (apenas o bit 0 indica tecla nova)

.eqv KB_DATA		0xFF200004	# Registrador de dados do teclado (ASCII da tecla)

# Configurações da Tela (Dimensões e bits/pixel)

.eqv SCREEN_W		320		# LARGURA da tela (W vem de WIDTH em inglês)

.eqv SCREEN_H		240		# ALTURA da tela (H vem de HEIGHT em inglês)

.eqv SCREEN_BYTES	76800		# Total de bytes da tela (320 x 240 = 76800)

# Configurações de Cenário / Tiles

.eqv TILE_W		16		# Largura do tile de cenário
.eqv TILE_H		16		# Altura do tile de cenário

# Paleta de Cores Básicas 8 bits (BB GGG RRR) - Blue, Green, Red
# **Ainda não sei o endereço das outras cores, mas parece que existe um conversor que lê a imagem e converte os sprites pro código - João Pedro

.eqv COR_PRETO		0x00
.eqv COR_BRANCO		0xFF
.eqv COR_VERMELHO	0x07
.eqv COR_TRANSPARENTE	0xFE		# Cor chave de transparência gerada pelo conversor HTML

# Configurações do Jogador (tamanho 16x16)

.eqv PLAYER_W		16		# Largura do jogador em pixels
.eqv PLAYER_H		16		# Altura do jogador em pixels
.eqv PLAYER_START_X	152		# Posição X inicial do jogador
.eqv PLAYER_START_Y	120		# Posição Y inicial do jogador
.eqv PLAYER_START_HP	3		# Vidas iniciais do jogador
.eqv PLAYER_SPEED	4		# Velocidade de movimento do jogador (pixels)
.eqv PLAYER_INVULN_TIME	30		# Frames de invencibilidade após receber dano

# Limites de Movimento do Jogador

.eqv PLAYER_MIN_X	0		# Limite esquerdo da tela
.eqv PLAYER_MAX_X	304		# Limite direito (SCREEN_W - PLAYER_W)
.eqv PLAYER_MIN_Y	32		# Limite superior (logo abaixo da HUD)
.eqv PLAYER_MAX_Y	224		# Limite inferior (SCREEN_H - PLAYER_H)

# Configuracoes do Inimigo 1 (tamanho 16x16)

.eqv ENEMY_W		16		# Largura do inimigo 1 em pixels
.eqv ENEMY_H		16		# Altura do inimigo 1 em pixels
.eqv ENEMY_START_X	152		# Posição X inicial do inimigo
.eqv ENEMY_START_Y	60		# Posição Y inicial do inimigo
.eqv ENEMY_START_DX	2		# Velocidade horizontal inicial do inimigo
.eqv ENEMY_SPEED	2		# Módulo da velocidade horizontal do inimigo
.eqv ENEMY_MIN_X	0		# Limite esquerdo da patrulha do inimigo
.eqv ENEMY_MAX_X	304		# Limite direito da patrulha (SCREEN_W - ENEMY_W)

# Configuracoes do Tiro (Projetil)

.eqv SHOT_W		4		# Largura do tiro em pixels
.eqv SHOT_H		4		# Altura do tiro em pixels
.eqv SHOT_SPEED		6		# Velocidade do tiro (pixels por frame)
.eqv SHOT_OFFSET_CENTER	6		# Deslocamento para centralizar o tiro no jogador
.eqv SHOT_OFFSET_FRONT	4		# Deslocamento inicial do tiro acima/à esquerda do jogador
.eqv SHOT_MIN_X		0		# Limite esquerdo do tiro
.eqv SHOT_MAX_X		316		# Limite direito do tiro (SCREEN_W - SHOT_W)
.eqv SHOT_MIN_Y		32		# Limite superior do tiro (HUD_H)
.eqv SHOT_MAX_Y		236		# Limite inferior do tiro (SCREEN_H - SHOT_H)

# Configuracoes da HUD e Coraçoes

.eqv HUD_X		0		# Posição X inicial da HUD
.eqv HUD_Y		0		# Posição Y inicial da HUD
.eqv HUD_W		320		# Largura da barra superior da HUD
.eqv HUD_H		32		# Altura da barra superior da HUD
.eqv HEART_W		12		# Largura do ícone de coração em pixels
.eqv HEART_H		12		# Altura do ícone de coração em pixels
.eqv HEART_Y		10		# Posição Y dos corações na HUD
.eqv HEART_1_X		10		# Posição X do 1º coração
.eqv HEART_2_X		28		# Posição X do 2º coração
.eqv HEART_3_X		46		# Posição X do 3º coração

# Controles de Teclado (Códigos ASCII)

.eqv KEY_W		119		# Mover para cima (w)
.eqv KEY_S		115		# Mover para baixo (s)
.eqv KEY_A		97		# Mover para esquerda (a)
.eqv KEY_D		100		# Mover para direita (d)
.eqv KEY_I		105		# Atirar para cima (i)
.eqv KEY_K		107		# Atirar para baixo (k)
.eqv KEY_J		106		# Atirar para esquerda (j)
.eqv KEY_L		108		# Atirar para direita (l)

# Configurações de Loop

.eqv FRAME_TIME		30		# Tempo de cada frame em milissegundos
