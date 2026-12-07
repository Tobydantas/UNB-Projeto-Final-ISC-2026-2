# arquivo responsavel pela leitura do teclado (MMIO)

# OBS: nao utilizamos ecall pois isso travaria o jogo até que algo fosse digitado

.text

# read_key: Verifica se ha tecla pressionada sem travar o jogo
# Saida: a0 = codigo ASCII da tecla (ou 0 se nenhuma tecla foi apertada)
read_key:
	li	t0, KB_CTRL		# Carrega endereco de controle do teclado
	lw	t1, 0(t0)		# Le o status do teclado
	andi	t1, t1, 1		# Isola o bit 0 (1 = tecla pronta, 0 = nada)
	beqz	t1, no_key		# Se for 0, pula para retornar 0

	li	t0, KB_DATA		# Carrega endereco de dados do teclado
	lw	a0, 0(t0)		# Le o valor ASCII da tecla para a0
	ret

no_key:
	li	a0, 0			# Retorna 0 indicando nenhuma tecla
	ret
	
