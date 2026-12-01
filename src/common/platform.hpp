#pragma once

#include <soc/rtc_cntl_reg.h>
#include <soc/soc.h>

namespace platform
{

[[noreturn]] inline void WaitForInterrupt() noexcept
{
#ifdef __XTENSA__
    for (;;)
    {
        asm volatile("waiti 0" ::: "memory");
    }
#else
#error "Unsupported Platform"
#endif
}

inline void ServiceSuperWatchdogTimer() noexcept
{
    if (REG_READ(RTC_CNTL_SWD_CONF_REG) & RTC_CNTL_SWD_FEED_INT)
    {
        REG_WRITE(RTC_CNTL_SWD_WPROTECT_REG, RTC_CNTL_SWD_WKEY_VALUE);
        REG_SET_BIT(RTC_CNTL_SWD_CONF_REG, RTC_CNTL_SWD_FEED);
        REG_WRITE(RTC_CNTL_SWD_WPROTECT_REG, 0);
    }
}

} // namespace platform