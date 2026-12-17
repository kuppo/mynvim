return {
  s(
    "mkembedded",
    fmt(
      [[
        TARGET := thumbv7m-none-eabi
        CXX := arm-none-eabi-g++
        CC := arm-none-eabi-gcc
        CFLAGS = $(common_flags) -std=c11 $(CPU_FLAGS) $(c_target_flags)
        CXXFLAGS = $(common_flags) -std=c++23 $(CPU_FLAGS) $(cxx_target_flags)
        LD = arm-none-eabi-ld
        OBJCOPY := arm-none-eabi-objcopy
        SIZE := arm-none-eabi-size
        
        LDFLAGS := -T linker.ld -Wl,--gc-sections -Wl,-e,Reset_Handler
        LDLIBS :=
        
        # common_flags := -Wall -Isrc/include -Isrc/FreeRTOS/include
        ## out of tree includes
        common_flags := -Wall -Isrc/include -I../FreeRTOS/FreeRTOS/Source/include \
        		-I../FreeRTOS/FreeRTOS/Source/portable/GCC/ARM_CM3
        
        
        CPU_FLAGS := -mcpu=cortex-m3 -mfloat-abi=soft -mthumb
        
        ## If you want to use the stdlib (newlib in arm gcc)
        # cxx_target_flags := -ffreestanding -nostdlib -fno-exceptions -fno-rtti -fno-use-cxa-atexit
        # c_target_flags := -ffreestanding -nostdlib
        cxx_target_flags := -ffreestanding -fno-exceptions -fno-rtti -fno-use-cxa-atexit
        c_target_flags := -ffreestanding
        
        exe_name := firmware.elf
        
        # FIXME: check if the srcs and objs are correct
        srcs := $(wildcard src/*.cpp)
        # FIXME: remember objs DON'T have path prefix
        objs := $(patsubst %.cpp,%.o,$(notdir $(srcs)))
        
        openocd := openocd -f interface/stlink.cfg -c "set FLASH_SIZE 0x20000" -f target/stm32f1x.cfg
        
        # freertos_srcs := $(wildcard src/FreeRTOS/*.c) src/FreeRTOS/heap/heap_4.c
        ## out of tree soruce
        freertos_srcs := $(wildcard ../FreeRTOS/FreeRTOS/Source/*.c) \
        		 ../FreeRTOS/FreeRTOS/Source/portable/MemMang/heap_4.c \
        		 ../FreeRTOS/FreeRTOS/Source/portable/GCC/ARM_CM3/port.c
        freertos_objs = $(patsubst %.c,%.o,$(notdir $(freertos_srcs)))
        
        .DEFAULT_GOAL = debug
        .PHONY: clean debug release run flash compdb openocd
        
        release: CXXFLAGS += -Os
        release: CFLAGS += -Os
        release: build/release/bin/$(exe_name)
        
        debug: CXXFLAGS += -g3 -O0
        ## If the c source code is from other repo we don't need optimization
        # debug: CFLAGS += -g3 -O0
        debug: CFLAGS += -Os
        debug: build/debug/bin/$(exe_name)
        
        # FIXME: check if the objs are correct
        build/debug/bin/$(exe_name): $(addprefix build/debug/,$(objs) $(freertos_objs)) | build/debug/bin
        	$(CXX) $(CXXFLAGS) $(LDFLAGS) -o $@ $^ $(LDLIBS)
        	@echo "Firmware size:"
        	@$(SIZE) $@
        
        # FIXME: check if the objs are correct
        build/release/bin/$(exe_name): $(addprefix build/release/,$(objs) $(freertos_objs)) | build/release/bin
        	$(CXX) $(CXXFLAGS) $(LDFLAGS) -o $@ $^ $(LDLIBS)
        	$(OBJCOPY) -O binary $@ $(@:.elf=.bin)
        	@echo "Firmware size:"
        	@$(SIZE) $@
        
        # FIXME: check if the src and objs are correct
        build/release/%.o: ../FreeRTOS/FreeRTOS/Source/%.c | build/release
        	$(CC) -c $(CFLAGS) -o $@ $<
        
        build/release/%.o: ../FreeRTOS/FreeRTOS/Source/portable/MemMang/%.c | build/release
        	$(CC) -c $(CFLAGS) -o $@ $<
        
        build/release/%.o: ../FreeRTOS/FreeRTOS/Source/portable/GCC/ARM_CM3/%.c | build/release
        	$(CC) -c $(CFLAGS) -o $@ $<
        
        build/release/%.o: src/%.cpp | build/release
        	$(CXX) -c $(CXXFLAGS) -o $@ $<
        	
        build/debug/%.o: ../FreeRTOS/FreeRTOS/Source/%.c | build/debug
        	$(CC) -c $(CFLAGS) -o $@ $<
        
        build/debug/%.o: ../FreeRTOS/FreeRTOS/Source/portable/MemMang/%.c | build/debug
        	$(CC) -c $(CFLAGS) -o $@ $<
        
        build/debug/%.o: ../FreeRTOS/FreeRTOS/Source/portable/GCC/ARM_CM3/%.c | build/debug
        	$(CC) -c $(CFLAGS) -o $@ $<
        
        build/debug/%.o: src/%.cpp | build/debug
        	$(CXX) -c $(CXXFLAGS) -o $@ $<
        
        # FIXME: add other dependencies here
        src/main.cpp: src/include/arm.hpp src/include/rcc.hpp src/include/gpio.hpp
        src/include/rcc.hpp: src/include/flash.hpp src/include/arm.hpp
        src/include/flash.hpp: src/include/arm.hpp
        src/include/gpio.hpp: src/include/arm.hpp src/include/rcc.hpp
        src/include/usb.hpp: src/include/rcc.hpp
        
        clean:
        	rm -rf ./build
        
        build build/release build/debug build/release/bin build/debug/bin build/lib build/tests:
        	mkdir -p $@
        
        run:
        	build/debug/bin/exe_debug
        
        compdb:
        	compiledb -n make
        
        flash: debug
        	$(openocd) -c "program build/debug/bin/firmware.elf verify reset exit"
        
        reflash: release
        	$(openocd) -c "program build/release/bin/firmware.elf verify reset exit"
        
        openocd: flash
        	$(openocd)
      ]],
      {},
      { delimiters = "[]" }
    )
  ),
  s(
    "makefile",
    fmt(
      [[
        {flags}{embedded_cpp_flags}
        {compilers}

        common_flags := -Wall -Werror -Isrc/include{embedded_flags}
        exe_name := {exe_name}

        # FIXME: check if the srcs and objs are correct
        srcs := $(wildcard src/*.{extension}){end_here}
        # FIXME: remember objs DON'T have path prefix
        objs := $(patsubst %.{extension},%.o,$(notdir $(srcs)))

        .DEFAULT_GOAL = debug
        .PHONY: clean debug release run{embedded_targets}

        release: {flag} += -O3 -g
        release: build/release/bin/$(exe_name)

        debug: {flag} += -g
        debug: build/debug/bin/exe_debug

        # FIXME: check if the objs are correct
        build/debug/bin/exe_debug: $(addprefix build/debug/,$(objs)) | build/debug/bin
        \t$({compiler}) $({flag}) -o $@ $^

        # FIXME: check if the objs are correct
        build/release/bin/$(exe_name): $(addprefix build/release/,$(objs)) | build/release/bin
        \t$({compiler}) $({flag}) -o $@ $^
        \tcd build/release/bin && \
        \t\tobjcopy --only-keep-debug $(exe_name) {exe_name}.debug && \
        \t\tstrip --strip-debug {exe_name} && \
        \t\tobjcopy --add-gnu-debuglink={exe_name}.debug {exe_name}

        # FIXME: check if the src and objs are correct
        build/release/%.o: src/%.{extension} | build/release
        \t$({compiler}) -c $({flag}) -o $@ $<

        build/debug/%.o: src/%.{extension} | build/debug
        \t$({compiler}) -c $({flag}) -o $@ $<

        # FIXME: add other dependencies here

        clean:
        \trm -rf ./build

        build build/release build/debug build/release/bin build/debug/bin build/lib build/tests:
        \tmkdir -p $@

        run:
        \tbuild/debug/bin/exe_debug

        {embedded_target}
      ]],
      {
        embedded_flags = c(1, {
          t(""),
          t(
            " --target=thumbv7m-none-eabi -mcpu=cortex-m3 -mfloat-abi=soft -ffreestanding -nostdlib -T linker.ld -Wl,--gc-sections, -fuse-ld=lld, -Wl,-e,Reset_Handler"
          ),
        }),
        flags = c(2, { t("CC := clang"), t("CXX := clang++") }),
        compilers = m(
          2,
          "clang++",
          "CXXFLAGS = $(common_flags) -std=c++20",
          "CFLAGS = $(common_flags) -std=c11"
        ),
        exe_name = i(3, "[Enter executable name]"),
        embedded_cpp_flags = m(2, "clang++", " -fno-exceptions -fno-rtti -fno-use-cxa-atexit"),
        embedded_targets = m(1, "target", " flash"),
        embedded_target = m(
          1,
          "target",
          "flash:\n\topenocd -f interface/stlink.cfg -f target/stm32f1x.cfg -c 'program firmware.elf verify reset exit'"
        ),
        compiler = m(2, "clang++", "CXX", "CC"),
        flag = m(2, "clang++", "CXXFLAGS", "CFLAGS"),
        extension = m(2, "clang++", "cpp", "c"),
        end_here = i(0),
      },
      { indent_string = [[\t]], repeat_duplicates = true }
    )
  ),
}
