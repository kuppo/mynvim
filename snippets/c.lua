return {
  s(
    "stm32_startup",
    fmt(
      [[
        extern "C" {
        extern unsigned int _estack;
        extern unsigned int _etext;
        extern unsigned int _sdata;
        extern unsigned int _edata;
        extern unsigned int _sbss;
        extern unsigned int _ebss;
        extern unsigned int _sidata;
        
        // C++ constructor function pointers
        typedef void (*constructor_fn)();
        extern constructor_fn __preinit_array_start[];
        extern constructor_fn __preinit_array_end[];
        extern constructor_fn __init_array_start[];
        extern constructor_fn __init_array_end[];
        
        void Reset_Handler();
        void Default_Handler();
        int main();
        }
        
        void Default_Handler() {
          while (1) {
          }
        }
        
        // Weak aliases for exception handlers
        extern "C" {
        void NMI_Handler() __attribute__((weak, alias("Default_Handler")));
        void HardFault_Handler() __attribute__((weak, alias("Default_Handler")));
        void MemManage_Handler() __attribute__((weak, alias("Default_Handler")));
        void BusFault_Handler() __attribute__((weak, alias("Default_Handler")));
        void UsageFault_Handler() __attribute__((weak, alias("Default_Handler")));
        void SVC_Handler() __attribute__((weak, alias("Default_Handler")));
        void DebugMon_Handler() __attribute__((weak, alias("Default_Handler")));
        void PendSV_Handler() __attribute__((weak, alias("Default_Handler")));
        void SysTick_Handler() __attribute__((weak, alias("Default_Handler")));
        
        void xPortPendSVHandler(void) __attribute__((naked));
        void xPortSysTickHandler(void);
        void vPortSVCHandler(void) __attribute__((naked));
        }
        
        // Cortex-M3 Vector Table
        __attribute__((section(".isr_vector"), used)) void (*const vector_table[])() = {
            (void (*)())(&_estack), // 0x0000: Initial Stack Pointer
            Reset_Handler,          // 0x0004: Reset Handler
            NMI_Handler,            // 0x0008: NMI Handler
            HardFault_Handler,      // 0x000C: Hard Fault Handler
            MemManage_Handler,      // 0x0010: MPU Fault Handler
            BusFault_Handler,       // 0x0014: Bus Fault Handler
            UsageFault_Handler,     // 0x0018: Usage Fault Handler
            0,
            0,
            0,
            0,                  // Reserved
            vPortSVCHandler,    // 0x002C: SVCall Handler
            DebugMon_Handler,   // 0x0030: Debug Monitor Handler
            0,                  // Reserved
            xPortPendSVHandler, // 0x0034: PendSV Handler
            xPortSysTickHandler // 0x0038: SysTick Handler
        };
        
        void Reset_Handler() {
          // 1. Copy .data section from Flash to RAM
          unsigned int *src = &_sidata;
          unsigned int *dest = &_sdata;
          while (dest < &_edata) {
            *dest++ = *src++;
          }
        
          // 2. Zero out .bss section in RAM
          dest = &_sbss;
          while (dest < &_ebss) {
            *dest++ = 0;
          }
        
          // 3. Invoke C++ static/global constructors
          unsigned int count = __preinit_array_end - __preinit_array_start;
          for (unsigned int i = 0; i < count; i++) {
            __preinit_array_start[i]();
          }
          count = __init_array_end - __init_array_start;
          for (unsigned int i = 0; i < count; i++) {
            __init_array_start[i]();
          }
        
          // 4. Run application entry point
          main();
        
          // 5. Catch if main ever returns
          while (1)
            ;
        }
    ]],
      {},
      { delimiters = "@#" } -- nasty hacking to disable delimiters
    )
  ),
}
