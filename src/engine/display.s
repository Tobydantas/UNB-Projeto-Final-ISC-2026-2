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
