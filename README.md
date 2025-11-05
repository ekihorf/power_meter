# STM32F042F6P6 LED Blink Project

This project demonstrates a simple LED blinking application for the STM32F042F6P6 microcontroller using STM32 Low-Layer (LL) drivers and CMake build system.

## Hardware

- **MCU**: STM32F042F6P6 (ARM Cortex-M0+)
- **Flash**: 32KB
- **RAM**: 6KB
- **Package**: TSSOP-20

## Features

- CMake-based build system
- STM32 Low-Layer (LL) drivers
- Release optimization (-Os)
- Cross-compilation for ARM Cortex-M0+
- Multiple flashing options (ST-Link, OpenOCD)
- LED blinking example on PA4

## Getting Started

### Cloning the Repository

Clone the repository with all submodules (recommended):
```bash
git clone --recursive https://github.com/your-username/stm32-project.git
cd stm32-project
```

Or if you already cloned without `--recursive`, initialize the submodules:
```bash
git clone https://github.com/your-username/stm32-project.git
cd stm32-project
git submodule update --init --recursive
```

## Prerequisites

### Required Tools

1. **ARM GNU Toolchain**
   ```bash
   # Ubuntu/Debian
   sudo apt install gcc-arm-none-eabi gdb-arm-none-eabi

   # Arch Linux
   sudo pacman -S arm-none-eabi-gcc arm-none-eabi-gdb

   # macOS (using Homebrew)
   brew install --cask gcc-arm-embedded
   ```

2. **CMake** (version 3.16 or higher)
   ```bash
   # Ubuntu/Debian
   sudo apt install cmake

   # Arch Linux
   sudo pacman -S cmake

   # macOS
   brew install cmake
   ```

3. **Flashing Tools** (choose one or more)
   
   **Option A: ST-Link Tools**
   ```bash
   # Ubuntu/Debian
   sudo apt install stlink-tools

   # Arch Linux
   yay -S stlink

   # macOS
   brew install stlink
   ```

   **Option B: OpenOCD**
   ```bash
   # Ubuntu/Debian
   sudo apt install openocd

   # Arch Linux
   sudo pacman -S openocd

   # macOS
   brew install openocd
   ```

   **Option C: J-Link Tools**
   ```bash
   # Download from SEGGER website (all platforms)
   # https://www.segger.com/downloads/jlink/
   
   # Ubuntu/Debian (after downloading .deb package)
   sudo dpkg -i JLink_Linux_x86_64.deb
   
   # Arch Linux
   yay -S jlink-software-and-documentation
   
   # macOS (after downloading .pkg)
   # Install the downloaded package
   ```

### STM32 HAL/LL Drivers

The STM32F0 HAL/LL drivers are included as a git submodule from the official STMicroelectronics repository:

**The submodule is already configured and ready to use!** 

If you cloned this repository without the `--recursive` flag, initialize the submodule:
```bash
git submodule update --init --recursive
```

The drivers are automatically sourced from:
```
STM32CubeF0/Drivers/STM32F0xx_HAL_Driver/
STM32CubeF0/Drivers/CMSIS/
```

Your project structure should look like this:
```
stm32-project/
├── CMakeLists.txt
├── cmake/
│   └── arm-none-eabi-gcc.cmake
├── Core/
│   ├── Inc/
│   │   ├── main.h
│   │   └── stm32f0xx_hal_conf.h
│   └── Src/
│       ├── main.c
│       └── system_stm32f0xx.c
├── STM32CubeF0/                    # Git submodule
│   └── Drivers/
│       ├── STM32F0xx_HAL_Driver/
│       └── CMSIS/
│   ├── STM32F0xx_HAL_Driver/
│   │   ├── Inc/
│   │   └── Src/
│   └── CMSIS/
│       ├── Device/
│       └── Include/
├── startup_stm32f042x6.s
├── STM32F042F6Px_FLASH.ld
└── README.md
```

## Building the Project

1. **Create build directory**
   ```bash
   mkdir build && cd build
   ```

2. **Configure the project**
   ```bash
   cmake -DCMAKE_BUILD_TYPE=Release ..
   ```

3. **Build the project**
   ```bash
   make -j$(nproc)
   ```

The build process will generate:
- `stm32-blink-project.elf` - Executable file
- `stm32-blink-project.hex` - Intel HEX format
- `stm32-blink-project.bin` - Binary format

## Flashing the Microcontroller

### Method 1: Using ST-Link (Recommended)

```bash
# Flash the binary
make flash

# Or manually:
st-flash write stm32-blink-project.bin 0x8000000
```

### Method 2: Using OpenOCD

```bash
# Flash using OpenOCD
make flash-openocd

# Or manually:
openocd -f interface/stlink.cfg -f target/stm32f0x.cfg -c "program stm32-blink-project.hex verify reset exit"
```

### Method 3: Using J-Link

```bash
# Flash using J-Link
make flash-jlink

# Or manually:
JLinkExe -device STM32F042F6 -if SWD -speed 4000 -CommandFile flash_script.jlink
```

### Additional Commands

```bash
# Erase flash (ST-Link)
make erase

# Erase flash (J-Link)
make erase-jlink

# Start debug server (OpenOCD)
make debug

# Start debug server (J-Link)
make debug-jlink

# Check file sizes
arm-none-eabi-size stm32-blink-project.elf
```

## Hardware Setup

1. Connect your debugger to the STM32F042F6P6:
   - **ST-Link**: Connect SWD pins (SWDIO, SWCLK, GND, VCC)
   - **J-Link**: Connect SWD pins (SWDIO, SWCLK, GND, VCC)
   - **OpenOCD**: Works with ST-Link or J-Link hardware
2. Connect an LED with appropriate resistor to PA4 (or modify LED_PIN in main.c)
3. Power the board

## LED Configuration

The example is configured for LED on **PA4**. To change the LED pin:

1. Open `Core/Src/main.c`
2. Modify the defines:
   ```c
   #define LED_PORT                GPIOA
   #define LED_PIN                 LL_GPIO_PIN_4  // Change this
   ```

## Debugging

### GDB Debugging with OpenOCD

1. Start OpenOCD debug server:
   ```bash
   make debug
   ```

2. In another terminal, start GDB:
   ```bash
   arm-none-eabi-gdb build/stm32-blink-project.elf
   (gdb) target extended-remote localhost:3333
   (gdb) monitor reset halt
   (gdb) load
   (gdb) continue
   ```

### GDB Debugging with J-Link

1. Start J-Link GDB server:
   ```bash
   make debug-jlink
   ```

2. In another terminal, start GDB:
   ```bash
   arm-none-eabi-gdb build/stm32-blink-project.elf
   (gdb) target extended-remote localhost:2331
   (gdb) monitor reset
   (gdb) monitor halt
   (gdb) load
   (gdb) continue
   ```

## Project Configuration

### CMake Options

- `CMAKE_BUILD_TYPE=Release`: Optimized build with -Os flag
- `CMAKE_BUILD_TYPE=Debug`: Debug build with -O0 -g flags

### MCU Configuration

The project is configured for:
- **CPU**: ARM Cortex-M0+
- **FPU**: Software floating point
- **Flash**: 32KB starting at 0x08000000
- **RAM**: 6KB starting at 0x20000000
- **Clock**: 8MHz HSI (internal oscillator)

## Troubleshooting

### Build Issues

1. **Toolchain not found**:
   - Ensure `arm-none-eabi-gcc` is in your PATH
   - Check installation with: `arm-none-eabi-gcc --version`

2. **Missing STM32 drivers**:
   - Initialize the git submodule: `git submodule update --init --recursive`
   - Ensure STM32CubeF0 directory exists in project root

### Flashing Issues

1. **ST-Link not detected**:
   ```bash
   # Check if ST-Link is detected
   st-info --probe
   ```

2. **Permission denied (Linux)**:
   ```bash
   # Add udev rules for ST-Link
   sudo cp /usr/share/doc/stlink-tools/examples/etc/udev/rules.d/49-stlinkv*.rules /etc/udev/rules.d/
   sudo udevadm control --reload-rules
   sudo udevadm trigger
   ```

3. **Target not found**:
   - Check connections
   - Verify target is powered
   - Try: `st-flash --reset write stm32-blink-project.bin 0x8000000`

4. **J-Link not detected**:
   ```bash
   # Check if J-Link is detected
   JLinkExe -CommanderScript /dev/stdin <<< "exit"
   
   # Or list USB devices to find J-Link
   lsusb | grep -i segger
   ```

5. **J-Link permission issues (Linux)**:
   ```bash
   # Add udev rules for J-Link (usually included with J-Link installation)
   # If not working, add user to dialout group:
   sudo usermod -a -G dialout $USER
   # Then logout and login again
   ```

6. **J-Link connection issues**:
   - Ensure J-Link drivers are properly installed
   - Check SWD connections (SWDIO, SWCLK, GND, VCC)
   - Try different SWD speeds: `JLinkExe -device STM32F042F6 -if SWD -speed 1000`

## License

This project is provided as-is for educational and development purposes.

## Additional Resources

- [STM32F042 Reference Manual](https://www.st.com/resource/en/reference_manual/dm00031936-stm32f0x1stm32f0x2stm32f0x8-advanced-armbased-32bit-mcus-stmicroelectronics.pdf)
- [STM32F042 Datasheet](https://www.st.com/resource/en/datasheet/stm32f042f6.pdf)
- [STM32 LL Driver Documentation](https://www.st.com/resource/en/user_manual/dm00116544-description-of-stm32f0-hal-and-lowlayer-drivers-stmicroelectronics.pdf)
