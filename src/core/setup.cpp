#include <cstdint>

extern "C"
{
    extern std::uint32_t __bss_start;
    extern std::uint32_t __bss_end;

    void              zero_bss();
}

extern "C" void zero_bss()
{
    volatile std::uint32_t* p   = &__bss_start;
    volatile std::uint32_t* end = &__bss_end;

    while (p < end)
    {
        *p++ = 0;
    }
}