cmake_minimum_required(VERSION 3.16)

# Set toolchain file before project definition
set(CMAKE_TOOLCHAIN_FILE ${CMAKE_CURRENT_SOURCE_DIR}/cmake/arm-none-eabi-gcc.cmake)

# Project definition
project(stm32-blink-project LANGUAGES C ASM)

# STM32 MCU configuration
set(MCU_FAMILY STM32F0xx)
set(MCU_MODEL STM32F042x6)
set(CPU_PARAMETERS
    -mcpu=cortex-m0plus
    -mthumb
    -mfloat-abi=soft)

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

# STM32 HAL/LL configuration
add_definitions(-DUSE_FULL_LL_DRIVER)
add_definitions(-D${MCU_MODEL})

# STM32CubeF0 submodule paths
set(CUBE_F0_PATH ${CMAKE_CURRENT_SOURCE_DIR}/STM32CubeF0)
set(HAL_DRIVER_PATH ${CUBE_F0_PATH}/Drivers/STM32F0xx_HAL_Driver)
set(CMSIS_PATH ${CUBE_F0_PATH}/Drivers/CMSIS)

# Check if STM32CubeF0 submodule is initialized
if(NOT EXISTS ${CUBE_F0_PATH}/Drivers)
    message(FATAL_ERROR "STM32CubeF0 submodule not found or not initialized. Please run:\n"
                        "git submodule update --init --recursive")
endif()

# Display STM32CubeF0 information
message(STATUS "Using STM32CubeF0 from: ${CUBE_F0_PATH}")
if(EXISTS ${CUBE_F0_PATH}/Release_Notes.html)
    message(STATUS "STM32CubeF0 submodule initialized successfully")
endif()

# Include directories
include_directories(
    ${CMAKE_CURRENT_SOURCE_DIR}/Core/Inc
    ${HAL_DRIVER_PATH}/Inc
    ${CMSIS_PATH}/Device/ST/STM32F0xx/Include
    ${CMSIS_PATH}/Include
)

# Collect source files
file(GLOB_RECURSE SOURCES
    "Core/Src/*.c"
    "${HAL_DRIVER_PATH}/Src/*ll*.c"
)

# Add startup file
set(STARTUP_FILE ${CMAKE_CURRENT_SOURCE_DIR}/startup_stm32f042x6.s)

# Create executable
add_executable(${PROJECT_NAME}.elf ${SOURCES} ${STARTUP_FILE})

# Linker script
set(LINKER_SCRIPT ${CMAKE_CURRENT_SOURCE_DIR}/STM32F042F6Px_FLASH.ld)
set_target_properties(${PROJECT_NAME}.elf PROPERTIES LINK_DEPENDS ${LINKER_SCRIPT})

# Compiler and linker flags
target_compile_options(${PROJECT_NAME}.elf PRIVATE
    ${CPU_PARAMETERS}
    -Wall
    -Wextra
    -Wpedantic
    -Wshadow
    -Wdouble-promotion
    -Wformat=2 -Wformat-truncation
    -Wundef
    -fno-common
    -ffunction-sections
    -fdata-sections
    $<$<COMPILE_LANGUAGE:ASM>:-x$<SEMICOLON>assembler-with-cpp>
)

target_link_options(${PROJECT_NAME}.elf PRIVATE
    ${CPU_PARAMETERS}
    -T${LINKER_SCRIPT}
    --specs=nano.specs
    -Wl,--gc-sections
    -Wl,--start-group
    -lc
    -lm
    -Wl,--end-group
    -Wl,--print-memory-usage
)

# Create hex and bin files
add_custom_command(TARGET ${PROJECT_NAME}.elf POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O ihex $<TARGET_FILE:${PROJECT_NAME}.elf> ${PROJECT_NAME}.hex
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:${PROJECT_NAME}.elf> ${PROJECT_NAME}.bin
    COMMENT "Building ${PROJECT_NAME}.hex and ${PROJECT_NAME}.bin"
)

# Print size information
add_custom_command(TARGET ${PROJECT_NAME}.elf POST_BUILD
    COMMAND ${CMAKE_SIZE} $<TARGET_FILE:${PROJECT_NAME}.elf>
    COMMENT "Size information:"
)

# Flash target using ST-Link
add_custom_target(flash
    COMMAND st-flash write ${PROJECT_NAME}.bin 0x8000000
    DEPENDS ${PROJECT_NAME}.elf
    COMMENT "Flashing ${PROJECT_NAME}.bin to STM32"
)

# Flash target using OpenOCD (alternative)
add_custom_target(flash-openocd
    COMMAND openocd -f interface/stlink.cfg -f target/stm32f0x.cfg -c "program ${PROJECT_NAME}.hex verify reset exit"
    DEPENDS ${PROJECT_NAME}.elf
    COMMENT "Flashing ${PROJECT_NAME}.hex using OpenOCD"
)

# Flash target using J-Link
add_custom_target(flash-jlink
    COMMAND JLinkExe -device STM32F042F6 -if SWD -speed 4000 -CommanderScript ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    DEPENDS ${PROJECT_NAME}.elf ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMENT "Flashing ${PROJECT_NAME}.hex using J-Link"
)

# Create J-Link script for flashing
add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "r" > ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "h" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "loadfile ${PROJECT_NAME}.hex" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "r" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "g" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "exit" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
    COMMENT "Creating J-Link script for flashing"
)

# Debug target using OpenOCD
add_custom_target(debug
    COMMAND openocd -f interface/stlink.cfg -f target/stm32f0x.cfg
    COMMENT "Starting OpenOCD debug server"
)

# Debug target using J-Link
add_custom_target(debug-jlink
    COMMAND JLinkGDBServerCLExe -device STM32F042F6 -if SWD -speed 4000 -port 2331
    COMMENT "Starting J-Link GDB server"
)

# Erase flash
add_custom_target(erase
    COMMAND st-flash erase
    COMMENT "Erasing STM32 flash"
)

# Erase flash using J-Link
add_custom_target(erase-jlink
    COMMAND JLinkExe -device STM32F042F6 -if SWD -speed 4000 -CommanderScript ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
    DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
    COMMENT "Erasing STM32 flash using J-Link"
)

# Create J-Link script for erasing
add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "r" > ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "h" >> ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "erase" >> ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
    COMMAND ${CMAKE_COMMAND} -E echo "exit" >> ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
    COMMENT "Creating J-Link script for erasing"
)
