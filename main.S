#include "config.inc"

.section .bss
.global disp_buf
.global hold_count
.global sleep_flag
disp_buf: .space 2 ; ADC-lukuarvon tallennus
hold_count: .space 1 ; Napin pitolaskuri
sleep_flag: .space 1


.section .text

.global __vector_6
.type __vector_6, @function

__vector_6: ; PORTA-keskeytys (PA7-nappi)

    push r16
    in r16, CPU_SREG
    push r16

    ; Poistetaan keskeytyksien kuuntelu (debounce)
    ldi r16, 0b00001000
    sts PORTA_PIN7CTRL, r16

    ; Aloitetaan ajastin, joka palauttaa keskeytyksen kuuntelun
    lds r16, TCA0_CTRLA
    ori r16, 1
    sts TCA0_CTRLA, r16

    pop r16
    out CPU_SREG, r16
    pop r16

    reti

.global __vector_7
.type __vector_7, @function

__vector_7: ; TCA0-keskeytys (Nappi-debounce ja 3 sekunnin pito-ominaisuus)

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
    cpi r16, 60 ; 60 * 50 ms = 3 s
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

    reti

.global __vector_12
.type __vector_12, @function

__vector_12: ; TCB0-keskeytys

    call mux_7_seg

    reti

.global main
.type main, @function

main: ; (RESET)

    clr r1

    sts hold_count, r1

    call input_disable
    call tca0_init
    call tcb0_init
    call sev_seg_init
    call button_init

    sei

MAIN_LOOP:

    ; Tarkistetaan, että pitääkö mennä unskuttaan niin kuin olis jo!
    lds r16, sleep_flag
    tst r16 ; Test for Zero or Minus
    breq MAIN_LOOP

    ;;;;; Valmistellaan nukahtaminen ;;;;;

    clr r16
    sts sleep_flag, r16 ; Nollataan lippu seuraavaa kertaa varten

    ; Sammutetaan 7-segmenttinäytön maa-transistorit
    ldi r16, 0b00000011
    sts PORTC_OUTCLR, r16

    ; Sammutetaan multiplex-ajastin
    lds r16, TCB0_CTRLA
    andi r16, ~(1 << 0)
    sts TCB0_CTRLA, r16

; Odotetaan että käyttäjä päästää napin
WAIT_RELEASE:
    lds r16, PORTA_IN
    sbrs r16, 7 ; Ohita hyppy, kun PA7 == 1 (nappi ylhäällä)
    rjmp WAIT_RELEASE

    ; Odotetaan vielä että kytkinvärähtely lakkaa karvalakkiajastimella
    ldi r16, 2
SLEEP_DELAY_1:
    ldi r17, 255
SLEEP_DELAY_2:
    ldi r18, 255
SLEEP_DELAY_3:
    dec r18
    brne SLEEP_DELAY_3
    dec r17
    brne SLEEP_DELAY_2
    dec r16
    brne SLEEP_DELAY_1

    ; Kuitataan mahdolliset keskeytysliput
    ldi  r16, (1 << 7)
    sts  PORTA_INTFLAGS, r16

    ; Low-level interrupt ja pull-up herätystä varten
    ldi r16, 0b00001101
    sts PORTA_PIN7CTRL, r16

    ; Unimoodi ja sen aktivointi
    ldi r16, 0b00000101
    sts SLPCTRL_CTRLA, r16

    ; Varmistetaan että keskeytykset ovat päällä,
    ; että ei käy samalla lailla kuin Prinsessa Ruususelle
    sei
    sleep

    ;;;;; Herääminen ;;;;;

    ; Estetään uudelleen nukahtaminen
    clr r16
    sts SLPCTRL_CTRLA, r16

    ; Kuitataan napin keskeytykset
    ldi  r16, (1 << 7)
    sts  PORTA_INTFLAGS, r16

    ; Palautetaan napin normaali tila
    ldi  r16, 0b00001011
    sts  PORTA_PIN7CTRL, r16

    ; Käynnistetään multiplexaus
    lds  r16, TCB0_CTRLA
    ori  r16, (1 << 0)
    sts  TCB0_CTRLA, r16

    sei ; Aktivoidaan keskeytykset ja jatketaan normaalia toimintaa

    rjmp MAIN_LOOP
