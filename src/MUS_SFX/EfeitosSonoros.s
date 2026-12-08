# EFEITOS SONOROS

.text

.globl SFX_HIT
.globl SFX_SHOOT
.globl SFX_DEATH1
.globl SFX_DEATH2

SFX_HIT:
	li a0,48		# define a nota
	li a1,1000		# define a duração da nota em ms
	li a2,120		# define o instrumento
	li a3,110		# define o volume
	li a7,31		# define o syscall
	ecall			# toca a nota
	jr ra

SFX_SHOOT:
	li a0,68		# define a nota
	li a1,1000		# define a duração da nota em ms
	li a2,127		# define o instrumento
	li a3,110		# define o volume
	li a7,31		# define o syscall
	ecall			# toca a nota
	jr ra
	
SFX_DEATH1:
	li a0,43		# define a nota
	li a1,2500		# define a duração da nota em ms
	li a2,120		# define o instrumento
	li a3,110		# define o volume
	li a7,31		# define o syscall
	ecall			# toca a nota
	jr ra
	
SFX_DEATH2:
	li a0,39		# define a nota
	li a1,2500		# define a duração da nota em ms
	li a2,121		# define o instrumento
	li a3,110		# define o volume
	li a7,31		# define o syscall
	ecall			# toca a nota
	jr ra


