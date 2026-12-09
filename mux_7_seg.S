#include "config.inc"

.section .bss
.global digit_idx
digit_idx: .space 1 ; Aktiivinen digitti

.section .text

; 7-segmenttikoodit (gfedcba, yhteiskatodi)
seg_table:
    .byte 0x3F, 0x06, 0x5B, 0x4F, 0x66  ; 0, 1, 2, 3, 4
    .byte 0x6D, 0x7D, 0x07, 0x7F, 0x6F  ; 5, 6, 7, 8, 9

; Digitien valintamaskit (PC0, PC1)
digit_mask:
    .byte 0x01, 0x02

.global pwm_stop_start
.type pwm_stop_start, @function

pwm_stop_start:
    ; Enable
    ldi r16, 1
    sts TCB1_CTRLA, r16

    ret


.global mux_7_seg
.type mux_7_seg, @function

mux_7_seg:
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

    ;;; PWM-himmennys ;;;
    ; Luetaan pwm_tick ja tallennetaan.
    ; jos debounce_etc funktiossa tämän tekisi, niin näyttö vilkkuisi hieman.
    ; Jatkuva luku ja kirjoitus ei ole optimein ratkaisu.
    ; Optimoinnilla voisi säästää muutaman kellosyklin.
    lds r17, pwm_ticks
    lds r18, pwm_ticks + 1
    sts TCB1_CCMP, r17
    sts TCB1_CCMP + 1, r18

    ; pwm-sammutus
    lds r16, pwm_cnt
    cpse r16, r1
    call pwm_stop_start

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

    ret

; Luku kahdeksi numeroksi
; sisään: r16 = 0..99
; ulos:   r16 = kymmenet, r17 = yksiköt
.global bin_to_digits
.type bin_to_digits, @function

bin_to_digits:
    mov r18, r16 ; työarvo
    clr r16 ; kymmenet
SUB10:
    cpi r18, 10
    brlo DONE
    subi r18, 10
    inc r16
    rjmp SUB10
DONE:
    mov r17, r18 ; yksiköt
    ret