#include "config.inc"


.global __vector_12
.type __vector_12, @function
__vector_12: ; TCB0-keskeytys
    push r16
    in r16, CPU_SREG
    push r16

    pop r16
    out CPU_SREG, r16
    pop r16

    reti

.section .text
.global main
.type main, @function

main: ; (RESET)

    call tcb0_init

    sei

MAIN_LOOP:

    ;;;;;;;;;; TYHJENNÄ ENNEN PULL REQUESTIA !!!!! ;;;;;;;;;;
    ; Ajastin testausta varten
    ldi r31, 100
DELAY_1:
    ldi r30, 255
DELAY_2:
    dec r30
    brne DELAY_2
    dec r31
    brne DELAY_1

    ; ADC-simulointi
    adiw r28, 1
    ;;;;;;;;;; TYHJENNÄ ENNEN PULL REQUESTIA !!!!! ;;;;;;;;;;

    rjmp MAIN_LOOP