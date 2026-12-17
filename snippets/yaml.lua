return {
  s(
    "clangd",
    fmt(
      [[
        ---
        If:
          PathMatch: [.*\.c, .*\.h]
          PathExclude: include/llvm-c/.* 
        CompileFlags:
          Add: [-xc, -std=c11]

        ---
        If:
          PathMatch: [.*\.hpp, .*\.H, .*\.cpp, .*\.cxx, .*\.cc, .*\.c\+\+, .*\.C]
          PathExclude: include/llvm-c/.*
        CompileFlags:
          Add: [-xc++, -std=c++20]

        ---
        CompileFlags:
          Add: [
            -Wall,
            -Werror,
            -Iinclude
          ]

        # For embedded
        ---
        CompileFlags:
          Add: [
            --target=thumbv7m-none-eabi,
            -mfloat-abi=soft,
            -ffreestanding,
            -nostdlib,
          ]

        # For embedded C++
        ---
        CompileFlags:
          Add: [
            -fno-exceptions,
            -fno-rtti,
            -fno-use-cxa-atexit,
          ]
      ]],
      {}
    )
  ),
}
