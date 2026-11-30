.equ CPU_SREG, 0x003F

.equ PORTD_DIR,      0x0440
.equ PORTD_DIRSET,   0x0441
.equ PORTD_DIRCLR,   0x0442
.equ PORTD_OUT,      0x0444
.equ PORTD_OUTSET,   0x0445
.equ PORTD_OUTCLR,   0x0446
.equ PORTD_OUTTGL,   0x0447
.equ PORTD_IN,       0x0448

.equ PORTD_DIR,      0x0460
.equ PORTD_DIRSET,   0x0461
.equ PORTD_DIRCLR,   0x0462
.equ PORTD_OUT,      0x0464
.equ PORTD_OUTSET,   0x0465
.equ PORTD_OUTCLR,   0x0466
.equ PORTD_OUTTGL,   0x0467
.equ PORTD_IN,       0x0468

.section .text
.global main
.type main, @function

main: ; (RESET)

MAIN_LOOP:

    rjmp MAIN_LOOP