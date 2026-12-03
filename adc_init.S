#include "config.inc"

.section .text
.global adc_init
.type adc_init, @function

adc_init:

    // Reduced size of sampling capacitance
    // VDD ref
    // Prescaler 4 (8 käyttäisi hiukan vähemmän virtaa, mutta hitaampi)
    // 3.33MHz / 4 = 833kHz

    ldi r16, 0b01010001
    sts ADC0_CTRLC, r16

    // AIN9 PE1 
    ldi r16, 0b00001001
    sts ADC0_MUXPOS, r16

    // 64 näytettä    
    ldi r16, 0b00000110
    sts ADC0_CTRLB, r16

    //CTRLA enable bitti jätetään nollaksi virrankäytön optimoimiseksi

    ret