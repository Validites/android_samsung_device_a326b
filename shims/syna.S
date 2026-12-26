// SPDX-License-Identifier: Apache-2.0
// Legacy ARM imports of libsynaFpSensorTestNwd.so. ARMv8 AArch32 has IDIV.
.syntax unified
.arm
.text
.macro entry symbol
    .global \symbol
    .type \symbol, %function
\symbol:
.endm

entry __aeabi_idiv
    sdiv r0, r0, r1
    bx lr
.size __aeabi_idiv, . - __aeabi_idiv

entry __aeabi_uidiv
    udiv r0, r0, r1
    bx lr
.size __aeabi_uidiv, . - __aeabi_uidiv

// AAPCS returns quotient in r0 and remainder in r1.
entry __aeabi_uidivmod
    udiv r2, r0, r1
    mls r1, r2, r1, r0
    mov r0, r2
    bx lr
.size __aeabi_uidivmod, . - __aeabi_uidivmod

// Old inline getc calls this when the read buffer is empty.
entry __srget
    b fgetc_unlocked
.size __srget, . - __srget
.section .note.GNU-stack,"",%progbits
