#include "config.inc"

.section .bss
.global disp_buf
disp_buf: .space 2 ; ADC-lukuarvon tallennus

.section .text

.global __vector_12
.type __vector_12, @function

__vector_12: ; TCB0-keskeytys

    call mux_7_seg

    reti

.global main
.type main, @function

main: ; (RESET)

    clr r1

    call tcb0_init

    ldi r16, 0xFF
    sts PORTD_DIR, r16

    ldi r16, 0b00000011
    sts PORTC_DIR, r16

    sei

MAIN_LOOP:

    ;;;;;;;;;; TYHJENNÄ ENNEN PULL REQUESTIA !!!!! ;;;;;;;;;;
    ; Ajastin testausta varten
    ldi r31, 30
DELAY_1:
    ldi r30, 255
DELAY_2:
    dec r30
    brne DELAY_2
    dec r31
    brne DELAY_1

    ; ADC-simulointi
    adiw r28, 1
    andi r29, 0x03

    ; Skaalataan adc-arvo 0-30 välille (adc * 30 / 1024)
    ldi r16, 30
    mul r28, r16 ; Kerrotaan alempi tavu
    movw r18, r0 ; Siirretään tulos r18 rekisteriin
    mul r29, r16 ; Kerrotaan ylempi tavu
    ; Lisätään ylemmät tavut
    ; (r1 ei täyty, koska ylemmässä tavussa on maksimissaan 3)
    add r19, r0
    clr r1

    ; Jakaminen onnistuu shiftaamalla 10 kertaa oikealle
    ; (Unohdetaan r18 ja shiftataan 2 kertaa r19)
    lsr  r19
    lsr  r19

    clr r16
div_10:
    cpi  r19, 10
    brlo save_digits
    subi r19, 10
    inc  r16
    rjmp div_10

save_digits:
    sts  disp_buf + 1, r16  ; Vasen digitti (kymmenet, 0..3)
    sts  disp_buf + 0, r19  ; Oikea digitti (ykköset, 0..9)

    ;;;;;;;;;; TYHJENNÄ ENNEN PULL REQUESTIA !!!!! ;;;;;;;;;;

    rjmp MAIN_LOOP