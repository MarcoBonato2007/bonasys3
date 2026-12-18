/* I'm not sure how to make this work properly with a Harvard architecture */
/* I will instructions in the first 32KiB and general data in the next 32KiB */

MEMORY
{
    IMEM (rx) : ORIGIN = 0x00000000, LENGTH = 64K
    DMEM (rw) : ORIGIN = 0x00000004, LENGTH = 64K-4 /* First four bytes for testing I/O */
}

SECTIONS
{  
    /* .text contains the executable instructions */
    .text :
    {
        *(.text*)
    } > IMEM

    /* Read-only constants */
    .rodata :
    {
        *(.rodata*)
    } > DMEM

    /* Initialized data follows after .rodata */
    .data :
    {
        *(.data*)
    } > DMEM

    /* Uninitialized data (zeroed by startup code, takes 0 bytes in binary) */
    .bss (NOLOAD) :
    {
        *(.bss*)
    } > DMEM

    _stack_top = ORIGIN(DMEM) + LENGTH(DMEM);
}
