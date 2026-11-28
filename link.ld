ENTRY(_start)

MEMORY
{
    /* 2 MB Main RAM in KSEG0 (cached), skipping first 64 KB reserved by BIOS */
    RAM (rwx) : ORIGIN = 0x80010000, LENGTH = 0x1F0000
}

SECTIONS
{
    /* 2048-byte PS-X EXE Header placed before RAM load address */
    .psx_exe_header 0x8000F800 : {
        BYTE(0x50); BYTE(0x53); BYTE(0x2D); BYTE(0x58); /* "PS-X" */
        BYTE(0x20); BYTE(0x45); BYTE(0x58); BYTE(0x45); /* " EXE" */
        LONG(0);                                        /* Text offset (unused) */
        LONG(0);                                        /* Data offset (unused) */
        LONG(_start);                                   /* Initial PC */
        LONG(_gp);                                      /* Initial $gp */
        LONG(__text_start);                             /* RAM load address */
        LONG(__exe_size);                               /* File size (multiple of 0x800) */
        LONG(0);                                        /* Data start (unused) */
        LONG(0);                                        /* Data size (unused) */
        LONG(__bss_start);                              /* BSS start */
        LONG(__bss_end - __bss_start);                  /* BSS size */
        LONG(0x801FFFF0);                               /* Initial $sp (top of 2 MB RAM) */
        LONG(0);                                        /* Initial $fp */
        . = ALIGN(0x800);                               /* Pad header to 2048 bytes */
    }

    .text 0x80010000 : {
        __text_start = .;
        *(.text.startup)
        *(.text*)
        *(.rodata*)
    } > RAM

    .data : {
        *(.data*)
        . = ALIGN(4);
        _gp = . + 0x7FF0;
        *(.sdata*)
        . = ALIGN(0x800); /* Pad executable payload to 2048-byte sector boundary */
        __text_end = .;
    } > RAM

    __exe_size = __text_end - __text_start;

    .bss (NOLOAD) : {
        . = ALIGN(4);
        __bss_start = .;
        *(.sbss*)
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > RAM

    /DISCARD/ : {
        *(.MIPS.abiflags)
        *(.reginfo)
        *(.comment)
        *(.note*)
    }
}
