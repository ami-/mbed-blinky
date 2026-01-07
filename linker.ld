/* LPC1768 Memory Layout */
MEMORY
{
    /* Flash memory: 512KB starting at 0x00000000 */
    FLASH (rx) : ORIGIN = 0x00000000, LENGTH = 512K
    
    /* Main SRAM: 32KB starting at 0x10000000 */
    /* (AHB SRAM0/1 at 0x2007C000 and 0x20080000 not used here) */
    RAM (rwx) : ORIGIN = 0x10000000, LENGTH = 32K
}

/* Entry point */
ENTRY(_start)

/* Provide _start symbol that points to our Reset_Handler */
PROVIDE(_start = Reset_Handler);

/* Section definitions */
SECTIONS
{
    /* Vector table at start of flash */
    .isr_vector :
    {
        . = ALIGN(4);
        KEEP(*(.isr_vector))
        . = ALIGN(4);
    } > FLASH
    
    /* Code and read-only data */
    .text :
    {
        . = ALIGN(4);
        *(.text)           /* .text sections (code) */
        *(.text*)          /* .text* sections (code) */
        *(.rodata)         /* .rodata sections (constants, strings, etc.) */
        *(.rodata*)        /* .rodata* sections (constants, strings, etc.) */
        . = ALIGN(4);
        _etext = .;        /* define a global symbols at end of code */
    } > FLASH
    
    /* Initialized data */
    .data :
    {
        . = ALIGN(4);
        _sdata = .;        /* create a global symbol at data start */
        *(.data)           /* .data sections */
        *(.data*)          /* .data* sections */
        . = ALIGN(4);
        _edata = .;        /* define a global symbol at data end */
    } > RAM AT> FLASH
    
    /* Uninitialized data */
    .bss :
    {
        . = ALIGN(4);
        _sbss = .;         /* define a global symbol at bss start */
        __bss_start__ = _sbss;
        *(.bss)
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        _ebss = .;         /* define a global symbol at bss end */
        __bss_end__ = _ebss;
    } > RAM
    
    /* Stack configuration */
    .stack (NOLOAD) :
    {
        . = ALIGN(8);
        . = . + 0x1000;    /* 4KB stack */
        . = ALIGN(8);
        _estack = .;       /* define a global symbol at stack end */
    } > RAM
    
    /* Remove unused sections */
    /DISCARD/ :
    {
        *(.ARM.extab*)
        *(.ARM.exidx*)
        *(.comment)
        *(.init*)
        *(.fini*)
        *(.eh_frame)
    }
}