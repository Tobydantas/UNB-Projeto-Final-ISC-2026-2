# EFEITO SONORO DE UM INIMIGO MORRENDO

.text
	li a0,39		# define a nota
	li a1,2500		# define a duração da nota em ms
	li a2,121		# define o instrumento
	li a3,127		# define o volume
	li a7,31		# define o syscall
	ecall			# toca a nota

	
	li a7,10		# define o syscall Exit
	ecall			# exit

