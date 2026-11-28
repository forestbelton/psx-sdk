.section .text.startup, "ax", @progbits
.set noreorder
.global _start

_start:
    /* Set global pointer ($gp) */
    la      $gp, _gp

    /* Clear .bss section */
    la      $t0, __bss_start
    la      $t1, __bss_end
    beq     $t0, $t1, .Lbss_done
    nop

.Lbss_loop:
    sw      $zero, 0($t0)
    addiu   $t0, $t0, 4
    blt     $t0, $t1, .Lbss_loop
    nop

.Lbss_done:
    /* Call main() */
    jal     main
    nop

    /* Hang safely if main() ever returns */
.Lhalt:
    b       .Lhalt
    nop
