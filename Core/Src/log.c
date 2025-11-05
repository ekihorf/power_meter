#include "log.h"
#include "timer.h"
#include <stdarg.h>

#ifdef USE_RTT
#include "SEGGER_RTT.h"
#endif

/**
 * @brief Level strings for log output
 */
static const char* level_strings[] = {
    "DEBUG",
    "INFO ",
    "WARN ",
    "ERROR"
};

#ifdef USE_RTT
/**
 * @brief Color sequences for each log level using RTT control sequences
 */
static const char* level_colors[] = {
    RTT_CTRL_TEXT_WHITE,   // DEBUG - white (default)
    RTT_CTRL_TEXT_BRIGHT_GREEN,   // INFO - bright green
    RTT_CTRL_TEXT_BRIGHT_YELLOW,  // WARNING - bright yellow
    RTT_CTRL_TEXT_BRIGHT_RED // ERROR - bright red
};
#endif

void log_init(void)
{
#ifdef USE_RTT
    SEGGER_RTT_Init();
    SEGGER_RTT_WriteString(0, "Logging system initialized\n");
#endif
}

/**
 * @brief Internal logging function
 * @param level Log level
 * @param format Printf-style format string
 * @param args Variable argument list
 */
static void log_internal(log_level_t level, const char* format, va_list args)
{
#ifdef USE_RTT
    /* Only log if level is enabled at compile time */
    if ((int)level >= (int)LOG_LEVEL) {
        uint32_t timestamp = timer_get_tick();
        
        /* Print timestamp with color */
        SEGGER_RTT_printf(0, "%s[%6u] %s: ", level_colors[level], timestamp, level_strings[level]);
        
        /* Print the actual message */
        SEGGER_RTT_vprintf(0, format, &args);
        
        /* Reset color and add newline */
        SEGGER_RTT_WriteString(0, RTT_CTRL_RESET "\n");
    }
#else
    /* Suppress unused parameter warnings when RTT is not available */
    (void)level;
    (void)format;
    (void)args;
#endif
}

void log_debug(const char* format, ...)
{
    va_list args;
    va_start(args, format);
    log_internal(LOG_LEVEL_DEBUG, format, args);
    va_end(args);
}

void log_info(const char* format, ...)
{
    va_list args;
    va_start(args, format);
    log_internal(LOG_LEVEL_INFO, format, args);
    va_end(args);
}

void log_warning(const char* format, ...)
{
    va_list args;
    va_start(args, format);
    log_internal(LOG_LEVEL_WARNING, format, args);
    va_end(args);
}

void log_error(const char* format, ...)
{
    va_list args;
    va_start(args, format);
    log_internal(LOG_LEVEL_ERROR, format, args);
    va_end(args);
}
