#include "config.inc"

.section .bss
.global disp_buf
disp_buf: .space 2 ; ADC-lukuarvon tallennus

.section .text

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

    sei

MAIN_LOOP:

    rjmp MAIN_LOOP
