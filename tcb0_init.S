#include "config.inc"

.section .text
.global tcb0_init
.type tcb0_init, @function

tcb0_init:
    ; Tämä jakso on sekä näytön virkistys että mittaustahdin aikaperusta
    ; (main.S laskee MEASURE_TICKS heräämistä per mittaus). Muuta jaksoa
    ; config.inc:n TICK_MS:stä.

    ; TOP-value (CLK_PER * TICK_MS)
    ldi r16, lo8(TICK_COUNTS)
    sts TCB0_CCMP, r16
    ldi r16, hi8(TICK_COUNTS)
    sts TCB0_CCMP + 1, r16

    ; Enable
    ldi r16, 1
    sts TCB0_CTRLA, r16

    ; CAPT-keskeytys
    ldi r16, 1
    sts TCB0_INTCTRL, r16

    ret
