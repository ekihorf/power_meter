#pragma once

#include <stdint.h>

/**
 * @brief Logging levels
 */
typedef enum {
    LOG_LEVEL_DEBUG = 0,
    LOG_LEVEL_INFO  = 1,
    LOG_LEVEL_WARNING = 2,
    LOG_LEVEL_ERROR = 3
} log_level_t;

/**
 * @brief Compile-time logging level selection
 * Define LOG_LEVEL to one of the log_level_t values to filter messages at compile time
 * Default is LOG_LEVEL_DEBUG (all messages enabled)
 */
#ifndef LOG_LEVEL
#define LOG_LEVEL LOG_LEVEL_DEBUG
#endif

/**
 * @brief Initialize the logging system
 * @note This function initializes RTT for logging output
 */
void log_init(void);

/**
 * @brief Log a debug message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
void log_debug(const char* format, ...);

/**
 * @brief Log an info message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
void log_info(const char* format, ...);

/**
 * @brief Log a warning message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
void log_warning(const char* format, ...);

/**
 * @brief Log an error message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
void log_error(const char* format, ...);
