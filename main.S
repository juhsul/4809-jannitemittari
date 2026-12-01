#include "config.inc"

.section .bss
digit_idx: .space 1 ; Aktiivinen digitti
disp_buf:  .space 2 ; ADC-lukuarvon tallennus

.section .text

; 7-segmenttikoodit (gfedcba, yhteiskatodi)
seg_table:
    .byte 0x3F, 0x06, 0x5B, 0x4F, 0x66  ; 0, 1, 2, 3, 4
    .byte 0x6D, 0x7D, 0x07, 0x7F, 0x6F  ; 5, 6, 7, 8, 9

; Digitien valintamaskit (PC0..PC1)
digit_mask:
    .byte 0x01, 0x02

.global __vector_12
.type __vector_12, @function

__vector_12: ; TCB0-keskeytys
    ; Tallennetaan työrekisterit ja tilarekisteri pinoon
    push r0
    push r1
    clr r1
    push r16
    in r16, CPU_SREG
    push r16
    push r17
    push r18
    push r19
    ; Z-osoitinrekisteri
    push r30
    push r31

    ; Nollataan keskeytyslippu
    ldi r16, 1
    sts TCB0_INTFLAGS, r16

    ; Sammutetaan kaikkien digittien maa-transistorit
    ldi r16, 0b00000011
    sts PORTC_OUTCLR, r16

    ; Lue ja kasvata digitti-indeksiä
    lds r17, digit_idx
    inc r17
    andi r17, 1 ; Kierrä 1 -> 0
    sts digit_idx, r17

    ; Hae disp_buf[digit_idx] --> numero (0..9)
    ldi ZL, lo8(disp_buf)
    ldi ZH, hi8(disp_buf)
    add ZL, r17 
    adc ZH, r1
    ld r18, Z

    ; Numero muuntaminen segmenttikuvaksi (seg_table[r18])
    ldi ZL, lo8(seg_table)
    ldi ZH, hi8(seg_table)
    add ZL, r18
    adc ZH, r1
    lpm r19, Z

    ; Sytytä ledit
    sts PORTD_OUT, r19

    ; Kytke transistori maahan kyseessä olevalle digitille
    ldi ZL, lo8(digit_mask)
    ldi ZH, hi8(digit_mask)
    add ZL, r17
    adc ZH, r1
    lpm r16, Z
    sts PORTC_OUTSET, r16

    ; Palautetaan työrekisterit ja tilarekisteri pinosta
    pop r31
    pop r30
    pop r19
    pop r18
    pop r17
    pop r16
    out CPU_SREG, r16
    pop r16
    pop r1
    pop r0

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