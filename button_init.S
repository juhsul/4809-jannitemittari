#include "config.inc"

.section .text
.global button_init
.type button_init, @function

button_init:

    ldi r16, (1 << 7) 
    sts PORTA_DIRCLR, r16
    ; Sisäinen pull-up ja keskeytys laskevalle reunalle
    ldi r16, 0b00001011
    sts PORTA_PIN7CTRL, r16

    ret