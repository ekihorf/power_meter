#include "stm32f0xx_hal.h"
#include "stm32f0xx_ll_rcc.h"
#include "stm32f0xx_ll_bus.h"
#include "stm32f0xx_ll_system.h"
#include "stm32f0xx_ll_exti.h"
#include "stm32f0xx_ll_cortex.h"
#include "stm32f0xx_ll_utils.h"
#include "stm32f0xx_ll_pwr.h"
#include "stm32f0xx_ll_dma.h"
#include "stm32f0xx_ll_gpio.h"

/* LED is connected to PA4 on STM32F042F6P6 (adjust according to your board) */
#define LED_PORT GPIOA
#define LED_PIN  LL_GPIO_PIN_4

/* SysTick tick counter */
static volatile uint32_t tick_count = 0;

void system_clock_config(void);
static void gpio_init(void);
uint32_t get_tick(void);
void delay_ms(uint32_t ms);

int main(void)
{
    /* Configure the system clock */
    system_clock_config();

    /* Initialize all configured peripherals */
    gpio_init();

    /* Infinite loop */
    while (1) {
        /* Toggle LED */
        LL_GPIO_TogglePin(LED_PORT, LED_PIN);

        /* Delay for 500ms */
        delay_ms(500);
    }
}

/**
 * @brief System Clock Configuration
 * @retval None
 */
void system_clock_config(void)
{
    /* HSI configuration and activation */
    LL_RCC_HSI_Enable();
    while (LL_RCC_HSI_IsReady() != 1) {
        /* Wait for HSI ready */
    }

    /* Set AHB prescaler: HCLK = SYSCLK = HSI = 8MHz */
    LL_RCC_SetAHBPrescaler(LL_RCC_SYSCLK_DIV_1);

    /* Sysclk activation on the HSI */
    LL_RCC_SetSysClkSource(LL_RCC_SYS_CLKSOURCE_HSI);
    while (LL_RCC_GetSysClkSource() != LL_RCC_SYS_CLKSOURCE_STATUS_HSI) {
        /* Wait for system clock switch to HSI */
    }

    /* Set APB1 prescaler */
    LL_RCC_SetAPB1Prescaler(LL_RCC_APB1_DIV_1);

    /* Update SystemCoreClock global variable */
    LL_SetSystemCoreClock(8000000);

    /* Configure SysTick for 1ms tick */
    SysTick_Config(8000000 / 1000);
}

/**
 * @brief GPIO Initialization Function
 * @param None
 * @retval None
 */
static void gpio_init(void)
{
    LL_GPIO_InitTypeDef gpio_init_struct = {0};

    /* GPIO Ports Clock Enable */
    LL_AHB1_GRP1_EnableClock(LL_AHB1_GRP1_PERIPH_GPIOA);

    /* Configure GPIO pin Output Level */
    LL_GPIO_ResetOutputPin(LED_PORT, LED_PIN);

    /* Configure GPIO pin : LED_PIN */
    gpio_init_struct.Pin = LED_PIN;
    gpio_init_struct.Mode = LL_GPIO_MODE_OUTPUT;
    gpio_init_struct.Speed = LL_GPIO_SPEED_FREQ_LOW;
    gpio_init_struct.OutputType = LL_GPIO_OUTPUT_PUSHPULL;
    gpio_init_struct.Pull = LL_GPIO_PULL_NO;
    LL_GPIO_Init(LED_PORT, &gpio_init_struct);
}

/**
 * @brief  Get current tick count
 * @param  None
 * @retval Current tick count in milliseconds
 */
uint32_t get_tick(void)
{
    return tick_count;
}

/**
 * @brief  SysTick-based delay function
 * @param  ms: delay in milliseconds
 * @retval None
 */
void delay_ms(uint32_t ms)
{
    uint32_t start_tick = get_tick();

    /* Wait until the specified time has elapsed */
    while ((get_tick() - start_tick) < ms) {
        /* Could add low power mode here if needed */
        __NOP();
    }
}

/**
 * @brief  SysTick interrupt handler
 * @param  None
 * @retval None
 */
void SysTick_Handler(void)
{
    /* Increment tick counter every millisecond */
    tick_count++;
}

/**
 * @brief  Hard Fault interrupt handler
 * @param  None
 * @retval None
 */
void HardFault_Handler(void)
{
    /* Trigger breakpoint for debugger */
    __BKPT(0);

    /* Disable interrupts and stay in infinite loop */
    __disable_irq();
    while (1) {
        /* Hard fault occurred - check debugger for details */
        __NOP();
    }
}

/**
 * @brief  This function is executed in case of error occurrence.
 * @retval None
 */
void Error_Handler(void)
{
    __BKPT(0);

    __disable_irq();
    while (1) {
        __NOP();
    }
}
