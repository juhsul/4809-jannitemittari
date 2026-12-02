#include "config.inc"

.section .text
.global debounce_etc
.type debounce_etc, @function

debounce_etc:
    push r16
    in r16, CPU_SREG
    push r16

    ; Nollataan ajastimen keskeytyslippu
    ldi r16, 1
    sts TCA0_INTFLAGS, r16

    ; Luetaan napin todellinen tila
    lds r16, PORTA_IN
    sbrc r16, 7 ; Skip if Bit in Register is Cleared
    ;(Napin toiminnallisuus suoritetaan vain jos nappi on oikeasti pohjassa)
    rjmp HOLD_ABORT

    ;;; TÄHÄN NAPIN YKSITTÄISEN PAINAMISEN TOIMINNALLISUUS ;;;

    ;;; Kolmen sekunnin napin pito-ominaisuus: ;;;
    ; Kasvatetaan laskuria
    lds r16, hold_count
    inc r16
    sts hold_count, r16
    cpi r16, 40 ; 40 * 50 ms = 2 s
    brlo HOLD_EXIT ; Lopetetaan keskeytys jos nappia ei painettu kolmea sekuntia

    ;;; 3 sekuntia täynnä ;;;
    ldi r16, 1
    sts sleep_flag, r16

HOLD_ABORT:
    ; Poistetaan ajastin käytöstä
    lds r16, TCA0_CTRLA
    andi r16, ~(1 << 0)
    sts TCA0_CTRLA, r16

    ; Nollataan ajastimen laskuri
    ldi r16, 0
    sts TCA0_CNT, r16
    sts TCA0_CNT + 1, r16

    ; Nollataan hold_count laskuri
    clr r16
    sts hold_count, r16

    ; Nollataan PORTA PA7 keskeytyslippu
    ldi r16, (1 << 7)
    sts PORTA_INTFLAGS, r16

    ; Palautetaan keskeytyksien kuuntelu nappissa
    ldi r16, 0b00001011
    sts PORTA_PIN7CTRL, r16

HOLD_EXIT:
    pop r16
    out CPU_SREG, r16
    pop r16

    ret
