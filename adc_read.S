#include "config.inc"

.section .text
.global adc_read
.type adc_read, @function

adc_read:

    ; enable
    ldi r16, 0x1
    sts ADC0_CTRLA, r16

    ; resetoidaan RESRDY lippu
    ldi r16, 0x1
    sts ADC0_INTFLAGS, r16

    ; aloitetaan mittaus
    ldi r16, 0x1
    sts ADC0_COMMAND, r16

POLL_LOOP:
    ; luetaan RESRDY
    lds r16, ADC0_INTFLAGS
    ; verrataan sen arvoa ja jos on 1 niin looppi loppuu
    sbrs r16, 0
    rjmp POLL_LOOP

    ; Talletetaan ylätavut ja alatavut
    lds r25, ADC0_RES + 1
    lds r24, ADC0_RES

    ; jaetaan 64:llä: ADC0_CTRLB = 0x6 = ACC64, laite summaa 64 näytettä
    ldi r18, 6
SHIFT_LOOP:
    lsr r25 ; ylätavun LSB putoaa C-lippuun
    ror r24 ; C nousee alatavun yläbitiksi
    dec r18
    brne SHIFT_LOOP

    ; skaalaus 0..1023 -> 0..99
    call scale

    ; kymmenet -> r16, yksiköt -> r17
    mov r16, r24
    call bin_to_digits

    ; disp_buf[0] ajaa PC0:aa (oikea digitti) ja disp_buf[1] PC1:tä (vasen)
    ldi ZL, lo8(disp_buf)
    ldi ZH, hi8(disp_buf)
    st Z+, r17 ; yksiköt
    st Z, r16 ; kymmenet

    ; sammutetaan ADC mittauksen välissä
    clr r16
    sts ADC0_CTRLA, r16

    ret

.global scale
.type scale, @function

; input:  r25:r24 = 0..1023
; output: r24 = 0..99
scale:
    ldi r22, 25
    mul r24, r22 ; r1 = (ala * 25) >> 8
    mov r23, r1
    mul r25, r22 ; ylä * 25 <= 75, mahtuu r0:hon
    add r23, r0
    clr r1
    mov r24, r23
    ret