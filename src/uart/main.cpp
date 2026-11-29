#include <cstdint>

extern "C"
{
    [[noreturn]] void firmware_main();
}

extern "C" [[noreturn]] void firmware_main()
{
    auto* const fifo = reinterpret_cast<volatile std::uint32_t*>(0x60000000);

    *fifo            = 'H';
    *fifo            = 'e';
    *fifo            = 'l';
    *fifo            = 'l';
    *fifo            = 'o';
    *fifo            = ' ';
    *fifo            = 'W';
    *fifo            = 'o';
    *fifo            = 'r';
    *fifo            = 'l';
    *fifo            = 'd';
    *fifo            = '\r';
    *fifo            = '\n';

    for (;;)
    {
    }
}