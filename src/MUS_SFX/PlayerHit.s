# EFEITO SONORO DO PLAYER LEVANDO HIT

.text
	li a0,48		# define a nota
	li a1,1000		# define a duração da nota em ms
	li a2,120		# define o instrumento
	li a3,127		# define o volume
	li a7,31		# define o syscall
	ecall			# toca a nota

	
	li a7,10		# define o syscall Exit
	ecall			# exit
