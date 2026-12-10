#include "config.inc"

.section .bss
.global disp_buf
.global hold_count
.global sleep_flag
.global pwm_cnt
.global pwm_ticks
.global btn_curr_state
.global btn_prev_state
.global wide_awake
disp_buf: .space 2 ; ADC-lukuarvon tallennus
hold_count: .space 1 ; Napin pitolaskuri
sleep_flag: .space 1
measure_count: .space 1 ; Mittausten tahtilaskuri
; Multipleksoinnin pulssinleveys
; (0 = 100%, 1 = 50%, 2 = 25% ... 6)
pwm_cnt: .space 1
pwm_ticks: .space 2 ; Multipleksoinnin ticks ajastimelle
btn_curr_state: .space 1
btn_prev_state: .space 1 ; Napin aikaisempi tila
wide_awake: .space 1

.section .text

.global __vector_6
.type __vector_6, @function

__vector_6: ; PORTA-keskeytys (PA7-nappi)

    push r16
    in r16, CPU_SREG
    push r16
    push r17

    lds r16, wide_awake
    ldi r17, 1
    cpse r16, r17 ; Compare Skip if Equal
    rjmp VEC6_END

    ; Poistetaan keskeytyksien kuuntelu (debounce)
    lds r16, PORTA_PIN7CTRL
    andi r16, ~(1 << 0)
    andi r16, ~(1 << 1)
    sts PORTA_PIN7CTRL, r16

    ; Aloitetaan ajastin, joka hoitaa debouncen yms.
    lds r16, TCA0_CTRLA
    ori r16, 1
    sts TCA0_CTRLA, r16

VEC6_END:
    pop r17
    pop r16
    out CPU_SREG, r16
    pop r16

    reti

.global __vector_7
.type __vector_7, @function

__vector_7: ; TCA0-keskeytys (Nappi-debounce ja pito-ominaisuus)

    call debounce_etc

    reti

.global __vector_12
.type __vector_12, @function

__vector_12: ; TCB0-keskeytys

    call mux_7_seg

    reti

.global __vector_13
.type __vector_13, @function

__vector_13: ; TCB1-keskeytys

    push r16
    in r16, CPU_SREG
    push r16

    ; Sammutetaan kaikkien digittien maa-transistorit
    ldi r16, 0b00000011
    sts PORTC_OUTCLR, r16

    ; Nollataan keskeytyslippu
    ldi r16, 1
    sts TCB1_INTFLAGS, r16

    ; Disabloidaan timer
    clr r16
    sts TCB1_CTRLA, r16

    pop r16
    out CPU_SREG, r16
    pop r16

    reti

.global main
.type main, @function

main: ; (RESET)

    clr r1

    sts hold_count, r1
    sts sleep_flag, r1

    ldi r16, 1
    sts btn_curr_state, r16
    sts wide_awake, r16
    sts pwm_cnt, r1

    call input_disable
    call tca0_init
    call tcb0_init
    call tcb1_init
    call sev_seg_init
    call button_init
    call adc_init

    sei

MAIN_LOOP:

    ; Mitataan joka MEASURE_TICKS herääminen (config.inc: MEASURE_MS)
    lds r16, measure_count
    inc r16
    cpi r16, MEASURE_TICKS
    brlo SAVE_COUNT
    call adc_read
    clr r16

SAVE_COUNT:
    sts measure_count, r16

    ; Tarkistetaan, että pitääkö mennä unskuttaan niin kuin olis jo!
    lds r16, sleep_flag
    tst r16 ; Test for Zero or Minus
    breq SLEEP_IDLE

    ;;;;; Valmistellaan nukahtaminen ;;;;;

    clr r16
    sts sleep_flag, r16 ; Nollataan lippu seuraavaa kertaa varten
    sts wide_awake, r16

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
    ; Power-down: oskillaattori sammuu, kaikki oheislaitteet pysähtyvät.
    ; Vain pinnin keskeytys herättää ja herääminen kestää kauemmin.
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

    ldi r16, 1
    sts wide_awake, r16

    rjmp MAIN_LOOP

SLEEP_IDLE:
    ; Varmistetaan että TCB0 herättää, muuten ei nukuta
    ; (datasheet 11.3.1: ilman keskeytystä laite ei herää koskaan)
    lds r16, TCB0_CTRLA
    sbrs r16, 0
    rjmp MAIN_LOOP
    lds r16, TCB0_INTCTRL
    sbrs r16, 0
    rjmp MAIN_LOOP

    ; Odotetaan seuraavaa TCB0-keskeytystä IDLE-tilassa
    ; IDLE: vain CPU-kello pysähtyy, oheislaitteet (TCB0, näyttö) jatkavat.
    ; Herääminen on välitön, koska kello ei sammu. SMODE=00, SEN=1.
    ldi r16, 0b00000001 ; SEN=1, SMODE=IDLE
    sts SLPCTRL_CTRLA, r16
    sleep
    rjmp MAIN_LOOP
