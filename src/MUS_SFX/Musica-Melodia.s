
# DIPTERA SONATA - SISTEMA DE MUSICA
# Arquivo: diptera.s

.data

# Quantidade de notas
NUM: .word 22

# Lista de notas e duracoes
NOTAS: .word
    62, 217,
    69, 217,
    62, 217,
    67, 217,
    62, 217,
    65, 217,
    62, 217,
    64, 5142,
    62, 217,
    60, 217,
    62, 217,
    71, 217,
    62, 217,
    69, 217,
    62, 217,
    67, 434,
    62, 217,
    70, 217,
    69, 217,
    67, 651,
    65, 217,
    64, 1928

# Variaveis de controle
indice:     .word 0
ponteiro:   .word 0
proximo:    .word 0
ativa:      .word 0


.text

# Exporta as rotinas para outros arquivos
.globl music_init
.globl music_update


# -----------------------------------------
# INICIALIZACAO DA MUSICA
# -----------------------------------------

music_init:

    # Ponteiro recebe endereco das notas
    la t0, NOTAS
    la t1, ponteiro
    sw t0, 0(t1)

    # Zera o indice
    la t0, indice
    sw zero, 0(t0)

    # Consulta o tempo atual
    li a7, 30
    ecall

    # Inicio da musica daqui a 500 ms
    addi a0, a0, 500

    la t0, proximo
    sw a0, 0(t0)

    # Ativa a musica
    li t0, 1
    la t1, ativa
    sw t0, 0(t1)

    jr ra


# -----------------------------------------
# ATUALIZACAO DA MUSICA
# Deve ser chamada continuamente pelo main
# -----------------------------------------

music_update:

    # Verifica se a musica esta ativa
    la t0, ativa
    lw t1, 0(t0)

    beqz t1, music_return

    # Consulta o tempo atual
    li a7, 30
    ecall

    mv t2, a0

    # Carrega o horario da proxima nota
    la t0, proximo
    lw t3, 0(t0)

    # Verifica se chegou a hora
    sub t4, t2, t3
    bltz t4, music_return

    # Carrega a nota e sua duracao
    la t0, ponteiro
    lw t1, 0(t0)

    lw a0, 0(t1)
    lw a1, 4(t1)

    # Atualiza o horario da proxima nota
    la t0, proximo
    lw t2, 0(t0)

    add t2, t2, a1
    sw t2, 0(t0)

    # Incrementa o indice
    la t0, indice
    lw t3, 0(t0)

    addi t3, t3, 1

    # Verifica se chegou ao final
    la t0, NUM
    lw t1, 0(t0)

    blt t3, t1, PROXIMA_NOTA

    # Reinicia a musica
    li t3, 0

    la t1, NOTAS
    la t0, ponteiro
    sw t1, 0(t0)

    j SALVAR_INDICE


PROXIMA_NOTA:

    # Avanca para a proxima nota
    la t0, ponteiro
    lw t1, 0(t0)

    addi t1, t1, 8

    sw t1, 0(t0)


SALVAR_INDICE:

    la t0, indice
    sw t3, 0(t0)

    # Reproduz a nota
    li a2, 26       # Instrumento
    li a3, 90      # Volume
    li a7, 31       # MIDI assincrono

    ecall


music_return:

    jr ra
