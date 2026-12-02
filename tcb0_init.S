#include "config.inc"

.section .text
.global tcb0_init
.type tcb0_init, @function

tcb0_init:
    ; TOP-value (3'333'333 / 16667 = 1/200 s vakiokellolla)
    ldi r16, lo8(16667)
    sts TCB0_CCMP, r16
    ldi r16, hi8(16667)
    sts TCB0_CCMP + 1, r16

    ; Enable
    ldi r16, 1
    sts TCB0_CTRLA, r16

    ; CAPT-keskeytys
    ldi r16, 1
    sts TCB0_INTCTRL, r16

    ret
