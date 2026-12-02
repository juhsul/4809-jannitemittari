#include "config.inc"

.section .text
.global sev_seg_init
.type sev_seg_init, @function

sev_seg_init:
    sts disp_buf, r1
    sts disp_buf + 1, r1

    ldi r16, 0xFF
    sts PORTD_DIR, r16

    ldi r16, 0b00000011
    sts PORTC_DIR, r16

    ret
