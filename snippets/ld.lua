return {
  s(
    "stm32",
    fmt(
      [[
        MEMORY
        {
            FLASH (rx)  : ORIGIN = 0x08000000, LENGTH = 64K
            RAM   (rwx) : ORIGIN = 0x20000000, LENGTH = 20K
        }

        _estack = ORIGIN(RAM) + LENGTH(RAM);

        SECTIONS
        {
            .isr_vector :
            {
                . = ALIGN(4);
                KEEP(*(.isr_vector))
                . = ALIGN(4);
            } > FLASH

            .text :
            {
                . = ALIGN(4);
                *(.text)
                *(.text*)
                *(.rodata)
                *(.rodata*)
                . = ALIGN(4);
                _etext = .;
            } > FLASH

            .data : AT (_etext)
            {
                . = ALIGN(4);
                _sdata = .;
                *(.data)
                *(.data*)
                . = ALIGN(4);
                _edata = .;
            } > RAM

            .bss :
            {
                . = ALIGN(4);
                _sbss = .;
                *(.bss)
                *(.bss*)
                *(COMMON)
                . = ALIGN(4);
                _ebss = .;
            } > RAM

            /* C++ Global Constructors */
            .preinit_array :
            {
                . = ALIGN(4);
                __preinit_array_start = .;
                KEEP(*(.preinit_array*))
                __preinit_array_end = .;
                . = ALIGN(4);
            } > FLASH

            .init_array :
            {
                . = ALIGN(4);
                __init_array_start = .;
                KEEP(*(SORT(.init_array.*)))
                KEEP(*(.init_array))
                __init_array_end = .;
                . = ALIGN(4);
            } > FLASH
        }
      ]],
      {},
      { delimiters = "[]" }
    )
  ),
}
