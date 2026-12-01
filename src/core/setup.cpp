#include <cstdint>

#include <soc/rtc_cntl_reg.h>
#include <soc/timer_group_reg.h>

namespace
{
extern "C" std::uint32_t __bss_start;
extern "C" std::uint32_t __bss_end;

constexpr std::uint32_t TIMG_WDT_UNLOCK_KEY =
#ifdef PLATFORM_ESP32S3
    1356348065
#else
#error "Unsupported platform"
#endif
    ;

void zero_bss() noexcept
{
    volatile std::uint32_t* p   = &__bss_start;
    volatile std::uint32_t* end = &__bss_end;

    while (p < end)
    {
        *p++ = 0;
    }
}

void disable_tg_wdt(unsigned int group) noexcept
{

    REG_WRITE(TIMG_WDTWPROTECT_REG(group), TIMG_WDT_UNLOCK_KEY);
    REG_CLR_BIT(TIMG_WDTCONFIG0_REG(group), TIMG_WDT_FLASHBOOT_MOD_EN);
    REG_CLR_BIT(TIMG_WDTCONFIG0_REG(group), TIMG_WDT_EN);
    REG_WRITE(TIMG_WDTWPROTECT_REG(group), 0);
}

void disable_rtc_wdt() noexcept
{
    REG_WRITE(RTC_CNTL_WDTWPROTECT_REG, TIMG_WDT_UNLOCK_KEY);
    REG_CLR_BIT(RTC_CNTL_WDTCONFIG0_REG, RTC_CNTL_WDT_FLASHBOOT_MOD_EN);
    REG_CLR_BIT(RTC_CNTL_WDTCONFIG0_REG, RTC_CNTL_WDT_EN);
    REG_WRITE(RTC_CNTL_WDTWPROTECT_REG, 0);
}

} // namespace

extern "C" void _init_setup() noexcept
{
    // Disable watchdogs during initialization
    // User applications can reenable them
    disable_tg_wdt(0);
    disable_tg_wdt(1);
    disable_rtc_wdt();

    zero_bss();
}
