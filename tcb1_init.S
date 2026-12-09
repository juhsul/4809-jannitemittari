#include "config.inc"

.section .text

.global pwm_ticks_reset
.type pwm_ticks_reset, @function
pwm_ticks_reset:
    ; pwm_ticks-muuttujan alustus
    ldi r16, lo8(TICK_COUNTS)
    sts pwm_ticks, r16
    ldi r16, hi8(TICK_COUNTS)
    sts pwm_ticks + 1, r16

    ret

.global tcb1_init
.type tcb1_init, @function
tcb1_init:
    call pwm_ticks_reset
    
    ; CAPT-keskeytys
    ldi r16, 1
    sts TCB1_INTCTRL, r16

    ret
