#include <cstdio>

#include <common/utility.hpp>

extern "C"
{
    extern "C" [[noreturn]] void main() noexcept
    {
        std::printf("Hello World!\n");
        fflush(stdout);

        for (;;)
        {
            // Feed the watchdog timer
            utility::ServiceSuperWatchdogTimer();
        }
    }
}
