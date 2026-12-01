#include <cstddef>
#include <cstdint>

#include <unistd.h>

#include <soc/soc.h>

extern "C" int _write(int fd, const void* buffer, std::size_t length)
{
#ifdef PLATFORM_ESP32S3
    if (fd != STDOUT_FILENO && fd != STDERR_FILENO)
        return -1;

    const auto* const data = static_cast<const char*>(buffer);
    auto* const       fifo = reinterpret_cast<volatile std::uint32_t*>(UART_FIFO_AHB_REG(0));

    for (size_t i = 0; i < length; ++i)
    {
        REG_WRITE(fifo, data[i]);
    }
#else
#error "Unsupported platform"
#endif
    return static_cast<int>(length);
}