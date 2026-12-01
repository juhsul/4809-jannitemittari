#include "config.inc"

.section .text
.global main
.type main, @function

main: ; (RESET)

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