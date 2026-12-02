#include "config.inc"

.section .bss
.global disp_buf
disp_buf: .space 2 ; ADC-lukuarvon tallennus

.section .text

.global __vector_6
.type __vector_6, @function

__vector_6: ; PORTA-keskeytys (PA7-nappi)

    push r16
    in r16, CPU_SREG
    push r16

    ldi r16, 0xFF
    sts PORTA_INTFLAGS, r16

    pop r16
    out CPU_SREG, r16
    pop r16

    reti

.global __vector_12
.type __vector_12, @function

__vector_12: ; TCB0-keskeytys

    call mux_7_seg

    reti

.global main
.type main, @function

main: ; (RESET)

    clr r1

    call tcb0_init
    call sev_seg_init
    call button_init

    sei

MAIN_LOOP:

    rjmp MAIN_LOOP
