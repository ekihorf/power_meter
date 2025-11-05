# STM32 Common CMake Functions
# This file contains reusable CMake functions for STM32 projects

# Function to configure STM32 project with LL drivers
function(stm32_configure_project)
    cmake_parse_arguments(
        STM32
        ""
        "MCU_FAMILY;MCU_MODEL;CPU;FPU;CUBE_PATH;RTT_PATH"
        "CPU_FLAGS"
        ${ARGN}
    )

    # Set MCU configuration globally
    set(MCU_FAMILY ${STM32_MCU_FAMILY} PARENT_SCOPE)
    set(MCU_MODEL ${STM32_MCU_MODEL} PARENT_SCOPE)
    
    # Set CPU parameters globally
    if(STM32_CPU_FLAGS)
        set(CPU_PARAMETERS ${STM32_CPU_FLAGS} PARENT_SCOPE)
    endif()

    # STM32 HAL/LL configuration
    add_definitions(-DUSE_FULL_LL_DRIVER)
    add_definitions(-D${STM32_MCU_MODEL})

    # STM32Cube paths - set globally
    set(CUBE_PATH ${STM32_CUBE_PATH} PARENT_SCOPE)
    set(HAL_DRIVER_PATH ${STM32_CUBE_PATH}/Drivers/${STM32_MCU_FAMILY}_HAL_Driver PARENT_SCOPE)
    set(CMSIS_PATH ${STM32_CUBE_PATH}/Drivers/CMSIS PARENT_SCOPE)

    # Convert relative paths to absolute paths
    if(NOT IS_ABSOLUTE ${STM32_CUBE_PATH})
        set(STM32_CUBE_PATH "${CMAKE_SOURCE_DIR}/${STM32_CUBE_PATH}")
    endif()
    
    if(STM32_RTT_PATH AND NOT IS_ABSOLUTE ${STM32_RTT_PATH})
        set(STM32_RTT_PATH "${CMAKE_SOURCE_DIR}/${STM32_RTT_PATH}")
    endif()

    # Check if STM32Cube submodule is initialized
    if(NOT EXISTS ${STM32_CUBE_PATH}/Drivers)
        message(FATAL_ERROR "${STM32_CUBE_PATH} submodule not found or not initialized. Please run:\n"
                            "git submodule update --init --recursive")
    endif()

    # Display STM32Cube information
    message(STATUS "Using ${STM32_CUBE_PATH} from: ${STM32_CUBE_PATH}")
    if(EXISTS ${STM32_CUBE_PATH}/Release_Notes.html)
        message(STATUS "${STM32_CUBE_PATH} submodule initialized successfully")
    endif()

    # RTT configuration - always required when RTT_PATH is provided
    if(STM32_RTT_PATH)
        if(NOT EXISTS ${STM32_RTT_PATH}/RTT)
            message(FATAL_ERROR "RTT submodule not found at ${STM32_RTT_PATH}. Please run:\n"
                                "git submodule update --init --recursive")
        endif()
        
        set(RTT_PATH ${STM32_RTT_PATH} PARENT_SCOPE)
        add_definitions(-DUSE_RTT)
        message(STATUS "RTT enabled from: ${STM32_RTT_PATH}")
    endif()

    # Include directories globally
    set(INCLUDE_DIRS
        ${CMAKE_CURRENT_SOURCE_DIR}/Core/Inc
        ${STM32_CUBE_PATH}/Drivers/${STM32_MCU_FAMILY}_HAL_Driver/Inc
        ${STM32_CUBE_PATH}/Drivers/CMSIS/Device/ST/${STM32_MCU_FAMILY}/Include
        ${STM32_CUBE_PATH}/Drivers/CMSIS/Include
    )
    
    # Add RTT include directories when RTT_PATH is provided
    if(STM32_RTT_PATH)
        list(APPEND INCLUDE_DIRS
            ${STM32_RTT_PATH}/RTT
            ${STM32_RTT_PATH}/Config
        )
    endif()
    
    include_directories(${INCLUDE_DIRS})
endfunction()

# Function to create STM32 executable with proper configuration
function(stm32_create_executable TARGET_NAME)
    cmake_parse_arguments(
        STM32
        ""
        "LINKER_SCRIPT;STARTUP_FILE;CUBE_PATH;MCU_FAMILY;RTT_PATH"
        "SOURCES"
        ${ARGN}
    )

    # Collect HAL/LL source files using the provided paths
    file(GLOB_RECURSE HAL_SOURCES
        "${STM32_CUBE_PATH}/Drivers/${STM32_MCU_FAMILY}_HAL_Driver/Src/*ll*.c"
    )

    # Collect RTT source files when RTT_PATH is provided
    set(RTT_SOURCES "")
    if(STM32_RTT_PATH)
        file(GLOB RTT_SOURCES
            "${STM32_RTT_PATH}/RTT/SEGGER_RTT.c"
            "${STM32_RTT_PATH}/RTT/SEGGER_RTT_printf.c"
        )
    endif()

    # Create executable
    add_executable(${TARGET_NAME} ${STM32_SOURCES} ${HAL_SOURCES} ${RTT_SOURCES} ${STM32_STARTUP_FILE})

    # Set output name with .elf extension
    set_target_properties(${TARGET_NAME} PROPERTIES OUTPUT_NAME "${TARGET_NAME}.elf")

    # Set linker script
    if(STM32_LINKER_SCRIPT)
        set_target_properties(${TARGET_NAME} PROPERTIES LINK_DEPENDS ${STM32_LINKER_SCRIPT})
    endif()

    # Compiler and linker flags
    target_compile_options(${TARGET_NAME} PRIVATE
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

    target_link_options(${TARGET_NAME} PRIVATE
        ${CPU_PARAMETERS}
        $<$<BOOL:${STM32_LINKER_SCRIPT}>:-T${STM32_LINKER_SCRIPT}>
        --specs=nano.specs
        -Wl,--gc-sections
        -Wl,--start-group
        -lc
        -lm
        -Wl,--end-group
        -Wl,--print-memory-usage
    )
endfunction()

# Function to add STM32 post-build targets (hex, bin, size info)
function(stm32_add_post_build_targets TARGET_NAME)
    # Create hex and bin files
    add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
        COMMAND ${CMAKE_OBJCOPY} -O ihex $<TARGET_FILE:${TARGET_NAME}> ${TARGET_NAME}.hex
        COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:${TARGET_NAME}> ${TARGET_NAME}.bin
        COMMENT "Building ${TARGET_NAME}.hex and ${TARGET_NAME}.bin"
    )

    # Print size information
    add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
        COMMAND ${CMAKE_SIZE} $<TARGET_FILE:${TARGET_NAME}>
        COMMENT "Size information:"
    )
endfunction()

# Function to add STM32 flash targets
function(stm32_add_flash_targets TARGET_NAME)
    # Flash target using ST-Link
    add_custom_target(flash
        COMMAND st-flash write ${TARGET_NAME}.bin 0x8000000
        DEPENDS ${TARGET_NAME}
        COMMENT "Flashing ${TARGET_NAME}.bin to STM32"
    )

    # Flash target using OpenOCD
    add_custom_target(flash-openocd
        COMMAND openocd -f interface/stlink.cfg -f target/stm32f0x.cfg -c "program ${TARGET_NAME}.hex verify reset exit"
        DEPENDS ${TARGET_NAME}
        COMMENT "Flashing ${TARGET_NAME}.hex using OpenOCD"
    )

    # Flash target using J-Link
    add_custom_target(flash-jlink
        COMMAND JLinkExe -device ${MCU_MODEL} -if SWD -speed 4000 -CommanderScript ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        DEPENDS ${TARGET_NAME} ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMENT "Flashing ${TARGET_NAME}.hex using J-Link"
    )

    # Create J-Link script for flashing
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMAND ${CMAKE_COMMAND} -E echo "r" > ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMAND ${CMAKE_COMMAND} -E echo "h" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMAND ${CMAKE_COMMAND} -E echo "loadfile ${TARGET_NAME}.hex" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMAND ${CMAKE_COMMAND} -E echo "r" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMAND ${CMAKE_COMMAND} -E echo "g" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMAND ${CMAKE_COMMAND} -E echo "exit" >> ${CMAKE_CURRENT_BINARY_DIR}/flash_jlink.jlink
        COMMENT "Creating J-Link script for flashing"
    )
endfunction()

# Function to add STM32 debug targets
function(stm32_add_debug_targets)
    # Debug target using OpenOCD
    add_custom_target(debug
        COMMAND openocd -f interface/stlink.cfg -f target/stm32f0x.cfg
        COMMENT "Starting OpenOCD debug server"
    )

    # Debug target using J-Link
    add_custom_target(debug-jlink
        COMMAND JLinkGDBServerCLExe -device ${MCU_MODEL} -if SWD -speed 4000 -port 2331
        COMMENT "Starting J-Link GDB server"
    )
endfunction()

# Function to add STM32 erase targets
function(stm32_add_erase_targets)
    # Erase flash using ST-Link
    add_custom_target(erase
        COMMAND st-flash erase
        COMMENT "Erasing STM32 flash"
    )

    # Erase flash using J-Link
    add_custom_target(erase-jlink
        COMMAND JLinkExe -device ${MCU_MODEL} -if SWD -speed 4000 -CommanderScript ${CMAKE_CURRENT_BINARY_DIR}/erase_jlink.jlink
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
endfunction()

# Convenience function to set up everything for an STM32 project
function(stm32_setup_project TARGET_NAME)
    cmake_parse_arguments(
        STM32
        ""
        "MCU_FAMILY;MCU_MODEL;CUBE_PATH;LINKER_SCRIPT;STARTUP_FILE;RTT_PATH"
        "SOURCES;CPU_FLAGS"
        ${ARGN}
    )

    # Configure the project
    stm32_configure_project(
        MCU_FAMILY ${STM32_MCU_FAMILY}
        MCU_MODEL ${STM32_MCU_MODEL}
        CUBE_PATH ${STM32_CUBE_PATH}
        CPU_FLAGS ${STM32_CPU_FLAGS}
        RTT_PATH ${STM32_RTT_PATH}
    )

    # Create executable
    stm32_create_executable(${TARGET_NAME}
        SOURCES ${STM32_SOURCES}
        LINKER_SCRIPT ${STM32_LINKER_SCRIPT}
        STARTUP_FILE ${STM32_STARTUP_FILE}
        CUBE_PATH ${STM32_CUBE_PATH}
        MCU_FAMILY ${STM32_MCU_FAMILY}
        RTT_PATH ${STM32_RTT_PATH}
    )

    # Add post-build targets
    stm32_add_post_build_targets(${TARGET_NAME})
    
    # Add flash targets
    stm32_add_flash_targets(${TARGET_NAME})
    
    # Add debug targets
    stm32_add_debug_targets()
    
    # Add erase targets
    stm32_add_erase_targets()
endfunction()
