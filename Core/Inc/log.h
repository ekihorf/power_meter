#pragma once

#include <stdint.h>

/**
 * @brief Logging levels (defined as macros for compile-time optimization)
 */
#define LOG_LEVEL_DEBUG   0
#define LOG_LEVEL_INFO    1
#define LOG_LEVEL_WARNING 2
#define LOG_LEVEL_ERROR   3

typedef enum {
    LOG_LEVEL_DEBUG_ENUM = LOG_LEVEL_DEBUG,
    LOG_LEVEL_INFO_ENUM  = LOG_LEVEL_INFO,
    LOG_LEVEL_WARNING_ENUM = LOG_LEVEL_WARNING,
    LOG_LEVEL_ERROR_ENUM = LOG_LEVEL_ERROR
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
 * @brief Internal logging function
 * @param level Log level
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
void log_message(log_level_t level, const char* format, ...);

/**
 * @brief Log a debug message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
#if LOG_LEVEL_DEBUG >= LOG_LEVEL
#define log_debug(format, ...) log_message(LOG_LEVEL_DEBUG, format, ##__VA_ARGS__)
#else
#define log_debug(format, ...) ((void)0)
#endif

/**
 * @brief Log an info message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
#if LOG_LEVEL_INFO >= LOG_LEVEL
#define log_info(format, ...) log_message(LOG_LEVEL_INFO, format, ##__VA_ARGS__)
#else
#define log_info(format, ...) ((void)0)
#endif

/**
 * @brief Log a warning message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
#if LOG_LEVEL_WARNING >= LOG_LEVEL
#define log_warning(format, ...) log_message(LOG_LEVEL_WARNING, format, ##__VA_ARGS__)
#else
#define log_warning(format, ...) ((void)0)
#endif

/**
 * @brief Log an error message
 * @param format Printf-style format string
 * @param ... Variable arguments for format string
 */
#if LOG_LEVEL_ERROR >= LOG_LEVEL
#define log_error(format, ...) log_message(LOG_LEVEL_ERROR, format, ##__VA_ARGS__)
#else
#define log_error(format, ...) ((void)0)
#endif
