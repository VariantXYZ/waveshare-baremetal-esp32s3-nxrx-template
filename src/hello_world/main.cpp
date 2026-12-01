#include <cstdio>

#include <common/platform.hpp>

extern "C" [[noreturn]] void main() noexcept
{
    std::printf("Hello World!\n");
    std::fflush(stdout);

    for (;;)
    {
        // Feed the watchdog timer
        platform::ServiceSuperWatchdogTimer();
    }
}
