#include <cstdint>

#include <soc/soc.h>

extern "C"
{
    [[noreturn]] void firmware_main();
}

extern "C" [[noreturn]] void firmware_main()
{
    auto* const fifo = reinterpret_cast<volatile std::uint32_t*>(UART_FIFO_AHB_REG(0));
    const char* s = "Hello World\r\n";
    
    auto c = s;
    while(*c != '\0')
    {
        // Note we explicitly will not write \0 to the fifo   
        REG_WRITE(fifo, *c);
        ++c;
    }

    for (;;)
    {
    }
}