cmake_minimum_required(VERSION 3.16)

# Set toolchain file before project definition
set(CMAKE_TOOLCHAIN_FILE ${CMAKE_CURRENT_SOURCE_DIR}/cmake/arm-none-eabi-gcc.cmake)

# Include STM32 common functions
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/stm32_common.cmake)

# Project definition
project(stm32-blink-project LANGUAGES C ASM)

# Project configuration
set(CMAKE_C_STANDARD 23)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

# Build type
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

# Optimization flags for Release
set(CMAKE_C_FLAGS_RELEASE "-Os -DNDEBUG")

# Project source files
file(GLOB_RECURSE PROJECT_SOURCES "Core/Src/*.c")

# Setup STM32 project with all common functionality
# Setup STM32 project with external dependencies
stm32_configure_project(
    MCU_FAMILY STM32F0xx
    MCU_MODEL STM32F042x6
    CUBE_PATH external/STM32CubeF0
    RTT_PATH external/RTT
    CPU_FLAGS -mcpu=cortex-m0plus -mthumb -mfloat-abi=soft
)

# Create the main executable
stm32_create_executable(stm32f042_blink
    SOURCES ${PROJECT_SOURCES}
    STARTUP_FILE ${CMAKE_SOURCE_DIR}/startup_stm32f042x6.s
    LINKER_SCRIPT ${CMAKE_SOURCE_DIR}/STM32F042F6Px_FLASH.ld
    CUBE_PATH external/STM32CubeF0
    MCU_FAMILY STM32F0xx
    RTT_PATH external/RTT
)

# Add post-build targets
stm32_add_post_build_targets(stm32f042_blink)
stm32_add_flash_targets(stm32f042_blink)
stm32_add_debug_targets()
stm32_add_erase_targets()
