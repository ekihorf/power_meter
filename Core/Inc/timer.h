#pragma once

#include <stdint.h>

/**
 * @brief Initialize the system timer (SysTick)
 * @note This function configures SysTick to generate interrupts every 1ms
 */
void timer_init(void);

/**
 * @brief Get the current system tick count
 * @return Current tick count in milliseconds since timer_init() was called
 */
uint32_t timer_get_tick(void);

/**
 * @brief Delay for a specified number of milliseconds
 * @param ms Number of milliseconds to delay
 */
void timer_delay_ms(uint32_t ms);
