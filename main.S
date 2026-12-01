#include "config.inc"

.section .text
.global main
.type main, @function

main: ; (RESET)

MAIN_LOOP:

    rjmp MAIN_LOOP