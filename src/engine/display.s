# Arquivo responsável pela parte gráfica

.text

# clear_screen: Preenche a tela (320x240) com uma cor
# Entrada: a0 = cor (8 bits)
clear_screen:
	li	t0, VGA_BASE
	li	t1, VGA_BASE
	li	t2, SCREEN_BYTES
	add	t1, t1, t2

clear_loop:
	sb	a0, 0(t0)
	addi	t0, t0, 1
	blt	t0, t1, clear_loop
	ret

# draw_rect: Desenha um retangulo preenchido
# Entradas: a0 = x, a1 = y, a2 = largura, a3 = altura, a4 = cor
draw_rect:
	li	t0, SCREEN_W
	mul	t1, a1, t0
	add	t1, t1, a0
	li	t0, VGA_BASE
	add	t1, t1, t0

	li	t2, 0
rect_row_loop:
	bge	t2, a3, rect_end
	mv	t3, t1
	li	t4, 0

rect_col_loop:
	bge	t4, a2, rect_next_row
	sb	a4, 0(t3)
	addi	t3, t3, 1
	addi	t4, t4, 1
	j	rect_col_loop

rect_next_row:
	addi	t1, t1, SCREEN_W
	addi	t2, t2, 1
	j	rect_row_loop

rect_end:
	ret

# draw_sprite: Desenha um sprite (matriz de bytes BB GGG RRR) ignorando pixels transparentes
# Entradas: a0 = x, a1 = y, a2 = largura, a3 = altura, a4 = endereco base do sprite (.data)
draw_sprite:
	li	t0, SCREEN_W
	mul	t1, a1, t0
	add	t1, t1, a0
	li	t0, VGA_BASE
	add	t1, t1, t0		# t1 = endereco inicial na memoria de video (VGA)

	mv	t5, a4			# t5 = ponteiro de leitura dos pixels do sprite
	li	t2, 0			# t2 = contador de linhas (y)

sprite_row_loop:
	bge	t2, a3, sprite_end
	mv	t3, t1			# t3 = ponteiro VGA da linha atual
	li	t4, 0			# t4 = contador de colunas (x)

sprite_col_loop:
	bge	t4, a2, sprite_next_row
	lbu	t6, 0(t5)		# Le 1 byte (pixel) do sprite
	li	t0, COR_TRANSPARENTE
	beq	t6, t0, sprite_skip_px	# Se for transparente, nao sobrescreve o fundo
	sb	t6, 0(t3)		# Pinta o pixel no Bitmap Display

sprite_skip_px:
	addi	t5, t5, 1		# Avanca para o proximo byte do sprite
	addi	t3, t3, 1		# Avanca para o proximo pixel na tela
	addi	t4, t4, 1
	j	sprite_col_loop

sprite_next_row:
	addi	t1, t1, SCREEN_W	# Desce uma linha na memoria VGA
	addi	t2, t2, 1
	j	sprite_row_loop

sprite_end:
	ret
