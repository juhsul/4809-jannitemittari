; Käyttämättömät pinnit asetataan ISC = INPUT_DISABLE -tilaan,
; jolloin kelluminen ei aiheuta turhaa virran kulutusta

#include "config.inc"

.section .text
.global input_disable
.type input_disable, @function

input_disable:
    ldi r16, 0x04

    sts PORTA_PIN0CTRL, r16
    sts PORTA_PIN1CTRL, r16
    sts PORTA_PIN2CTRL, r16
    sts PORTA_PIN3CTRL, r16
    sts PORTA_PIN4CTRL, r16
    sts PORTA_PIN5CTRL, r16
    sts PORTA_PIN6CTRL, r16
    ; Nappi pinnissä PA7

    ; 7-segment digit 0
    ; 7-segment digit 1
    sts PORTC_PIN2CTRL, r16
    sts PORTC_PIN3CTRL, r16
    sts PORTC_PIN4CTRL, r16
    sts PORTC_PIN5CTRL, r16
    sts PORTC_PIN6CTRL, r16
    sts PORTC_PIN7CTRL, r16

    ; 7-segmenttinäytön segmentit pinneissä PD0 - PD7

    sts PORTE_PIN0CTRL, r16
    ; ADC-mittaus tehdään muxerin kautta, joten digitaalisen tulon voi disabloida
    sts PORTE_PIN1CTRL, r16
    sts PORTE_PIN2CTRL, r16
    sts PORTE_PIN3CTRL, r16

    sts PORTF_PIN0CTRL, r16
    sts PORTF_PIN1CTRL, r16
    sts PORTF_PIN2CTRL, r16
    sts PORTF_PIN3CTRL, r16
    sts PORTF_PIN4CTRL, r16
    sts PORTF_PIN5CTRL, r16
    sts PORTF_PIN6CTRL, r16

    ret
