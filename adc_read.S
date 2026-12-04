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
    lds r16, ADC0_RES + 1
    lds r17, ADC0_RES


    ; kokonaisarvo lasketaan kaavalla highbytes * 256 + lowbytes
    


    ret