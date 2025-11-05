#include "timer.h"
#include "stm32f0xx_ll_cortex.h"
#include "stm32f0xx_ll_rcc.h"
#include "stm32f0xx_hal.h"

/* SysTick tick counter */
static volatile uint32_t tick_count = 0;

void timer_init(void)
{
    /* Configure SysTick to generate interrupt every 1ms */
    /* SystemCoreClock is set by system_stm32f0xx.c */
    LL_SYSTICK_SetClkSource(LL_SYSTICK_CLKSOURCE_HCLK);
    
    /* Configure SysTick for 1ms tick */
    SysTick_Config(SystemCoreClock / 1000);
    
    /* Enable SysTick interrupt */
    LL_SYSTICK_EnableIT();
}

uint32_t timer_get_tick(void)
{
    return tick_count;
}

void timer_delay_ms(uint32_t ms)
{
    uint32_t start_tick = timer_get_tick();
    while ((timer_get_tick() - start_tick) < ms) {
        /* Wait */
    }
}

/**
 * @brief SysTick interrupt handler
 * @note This function increments the tick counter every 1ms
 */
void SysTick_Handler(void)
{
    tick_count++;
}
