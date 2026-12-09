#include "config.inc"

.section .text
.global debounce_etc
.type debounce_etc, @function

debounce_etc:
    push r16
    in r16, CPU_SREG
    push r16
    push r17
    push r18

    ; Nollataan ajastimen keskeytyslippu
    ldi r16, 1
    sts TCA0_INTFLAGS, r16

    ; Aikaisemman tilan tallennus
    lds r16, btn_curr_state
    sts btn_prev_state, r16

    ; Luetaan napin todellinen tila
    lds r16, PORTA_IN
    bst r16, 7
    clr r17
    bld r17, 0 ; Tallennetaan napin arvo r17 rekisteriin
    sts btn_curr_state, r17
    sbrc r16, 7 ; Skip if Bit in Register is Cleared
    ;(Napin toiminnallisuus suoritetaan vain jos nappi on oikeasti pohjassa)
    rjmp HOLD_ABORT

    ;;; NAPIN YKSITTÄISEN PAINAMISEN TOIMINNALLISUUS ;;;
    lds r16, btn_curr_state
    lds r17, btn_prev_state
    cp r16, r17
    breq NO_PWM ; Jos napin tila on sama kuin aikaisemmin, ei säädetä pwm

    lds r16, pwm_cnt
    inc r16
    sts pwm_cnt, r16
    cpi r16, 6
    brlo PWM ; Ei hypätä kun pwm-arvo on jo pienimmässä pulssisuhteessa (6)
    clr r16 ; Nollataan ja siirrytään kirkkaimpaan pulssisuhteeseen
    sts pwm_cnt, r16
    call pwm_ticks_reset ; Palautetaan pwm_ticks alkuarvoonsa
    ; Kirkkain pulssisuhde hoituu aikaisemmalla toiminnallisuudella
    ; Hypätään pulssisuteen säädön yli
    rjmp NO_PWM 

PWM:
    ; TOP-value TCB1
    lds r17, pwm_ticks
    lds r18, pwm_ticks + 1

    ; Jaetaan kahdella (shiftataan oikealle 1)
    lsr r18 ; Ylempi tavu ensin
    sts pwm_ticks + 1, r18
    ror r17
    sts pwm_ticks, r17

    ; TOP-arvo
    sts TCB1_CCMP, r17
    sts TCB1_CCMP + 1, r18

    call pwm_stop_start

NO_PWM: ; Jatkaa keskeytyksen seuraavaan kohtaan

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
    pop r18
    pop r17
    pop r16
    out CPU_SREG, r16
    pop r16

    ret
