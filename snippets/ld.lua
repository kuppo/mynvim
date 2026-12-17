return {
  s(
    "stm32",
    fmt(
      [[
        MEMORY
        {
            FLASH (rx)  : ORIGIN = 0x08000000, LENGTH = 128K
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

                *(.init)
                *(.fini)
                __preinit_array_start = .;
                KEEP(*(.preinit_array))
                KEEP(*(SORT(.preinit_array.*)))
                __preinit_array_end = .;
                __init_array_start = .;
                KEEP(*(SORT(.init_array.*)))
                KEEP(*(.init_array))
                __init_array_end = .;
                KEEP(*(.fini_array.*))
                KEEP(*(.fini_array))
                . = ALIGN(4);
            } > FLASH

            .data :
            {
                . = ALIGN(4);
                _sdata = .;
                *(.data)
                *(.data*)
                . = ALIGN(4);
                _edata = .;
            } > RAM AT> FLASH

            _sidata = LOADADDR(.data);

            .bss (NOLOAD) :
            {
                . = ALIGN(4);
                _sbss = .;
                *(.bss)
                *(.bss*)
                *(COMMON)
                . = ALIGN(4);
                _ebss = .;
            } > RAM
        }
      ]],
      {},
      { delimiters = "[]" }
    )
  ),
}
