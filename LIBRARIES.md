# Logging and Timer Libraries

This project includes two custom libraries for STM32 development:

## Timer Library (`timer.h/timer.c`)

Provides SysTick-based timing functionality:

- `timer_init()` - Initialize SysTick for 1ms interrupts
- `timer_get_tick()` - Get current millisecond tick count
- `timer_delay_ms(ms)` - Blocking delay function

## Logging Library (`log.h/log.c`)

RTT-based logging with multiple levels and compile-time filtering:

### Logging Levels
- `LOG_LEVEL_DEBUG` (0) - Detailed debug information
- `LOG_LEVEL_INFO` (1) - General information
- `LOG_LEVEL_WARNING` (2) - Warning messages
- `LOG_LEVEL_ERROR` (3) - Error messages

### Functions
- `log_init()` - Initialize logging system (RTT)
- `log_debug(format, ...)` - Debug level logging
- `log_info(format, ...)` - Info level logging  
- `log_warning(format, ...)` - Warning level logging
- `log_error(format, ...)` - Error level logging

### Compile-time Log Level Configuration

Set the logging level at compile time by defining `LOG_LEVEL`:

```c
// Only show warnings and errors
#define LOG_LEVEL LOG_LEVEL_WARNING

// Show all messages (default)
#define LOG_LEVEL LOG_LEVEL_DEBUG
```

Or in CMake:
```cmake
add_definitions(-DLOG_LEVEL=LOG_LEVEL_INFO)
```

### Output Format

Log messages include timestamp and level:
```
[  1523] INFO : STM32F042F6P6 LED Blink Example
[  1524] INFO : LED connected to PA4
[  1525] DEBUG: Starting main loop...
[  2025] DEBUG: LED ON (loop: 1)
[  2525] DEBUG: LED OFF (loop: 1)
```

### Usage Example

```c
#include "timer.h"
#include "log.h"

int main(void) {
    // Initialize systems
    timer_init();
    log_init();
    
    // Use logging
    log_info("System started");
    log_debug("Debug info: value = %d", 42);
    log_warning("Low battery: %d%%", battery_level);
    log_error("Critical failure in module %s", module_name);
    
    // Use timer
    timer_delay_ms(1000);
    uint32_t uptime = timer_get_tick();
    log_info("Uptime: %u ms", uptime);
}
```

## Dependencies

- Requires RTT submodule for logging functionality
- RTT is enabled when `USE_RTT` is defined (automatic when RTT_PATH is set in CMake)
- Logging functions are no-ops when RTT is not available
