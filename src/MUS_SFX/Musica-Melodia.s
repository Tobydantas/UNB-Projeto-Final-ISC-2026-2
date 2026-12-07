# DIPTERA SONATA, MUSICA DA FASE INICIAL.

.data
# Numero de Notas a tocar
NUM: .word 22

# lista de nota,duracao,nota,duracao,nota,duracao,...
# Notas do Synth da Musica, primeira parte
NOTAS: 62, 217, 69, 217, 62, 217, 67, 217, 62, 217, 65, 217, 62, 217, 64, 5142, 62, 217, 60, 217, 62, 217, 71, 217, 62, 217, 69, 217, 62, 217, 67, 434, 62, 217, 70, 217, 69, 217, 67, 651, 65, 217, 64, 1928

.text
	la s0,NUM		# define o endereco do numero de notas
	lw s1,0(s0)		# le o numero de notas
	li a2,26		# define o instrumento
	li a3,100		# define o volume
	
	li a0,500		# passa a duracao para a pausa
	li a7,32		# define a chamada de syscal para sleep
	ecall			# chama o sistema para esperar meio segundo ate comecar

ZERAR:	li t0,0			# zera o contador de notas
	la s0,NOTAS		# define o endereco das notas
	
LOOP:	beq t0,s1, ZERAR	# contador chegou no final? entao  va para FIM
	lw a0,0(s0)		# le o valor da nota
	lw a1,4(s0)		# le a duracao da nota
	li a7,31		# define a chamada de syscall para midiout
	ecall			# toca a nota
	
	mv a0,a1		# passa a duracao da nota para a pausa
	li a7,32		# define a chamada de syscal para sleep
	ecall			# realiza uma pausa de a0 ms
	
	li t1,7			# t1 recebe 8, a nota em que tera maior pausa
	bne t0,t1,NPAUSA 	# se o contador n eh igual a nota esperada, pula os comandos abaixo
	li a0,1928		# passa a duracao da nota para a pausa
	ecall			# realiza uma pausa de a0 ms
	
NPAUSA: addi s0,s0,8		# incrementa para o endereco da proxima nota
	addi t0,t0,1		# incrementa o contador de notas
	
	j LOOP			# volta ao loop
				
	li a7,10		# define o syscall Exit
	ecall			# exit

