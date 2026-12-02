#include "config.inc"

.section .text
.global tca0_init
.type tca0_init, @function

tca0_init:
    ; TOP-value (3'333'333 / ( 1 / 50 ms ) / 4 (prescaler)
    ; = 41667
    ldi r16, lo8(41667)
    sts TCA0_PER, r16
    ldi r16, hi8(41667)
    sts TCA0_PER + 1, r16

    ; Prescaler 4
    ldi r16, 0x4
    sts TCA0_CTRLA, r16

    ; CAPT-keskeytys
    ldi r16, 1
    sts TCA0_INTCTRL, r16

    ret
