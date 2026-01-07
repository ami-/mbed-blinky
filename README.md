# mbed-blinky - Zig LED Blinker for NXP LPC1768

A bare metal Zig application that blinks the 4 onboard LEDs on an mbed LPC1768 board.

## Hardware

- **Board**: mbed NXP LPC1768
- **MCU**: NXP LPC1768 (ARM Cortex-M3, 100MHz, 64KB RAM, 512KB Flash)
- **LEDs**: 4 user LEDs (LED1-LED4) on pins P1.18, P1.20, P1.21, P1.23 (active HIGH)

## Building

### Prerequisites
- Zig 0.15.2 or later

### Build Commands

```bash
# Build release (optimized for size, ~112 bytes)
zig build -Doptimize=ReleaseSmall

# Build and flash to mbed device
zig build flash -Doptimize=ReleaseSmall

# Show binary size
zig build size -Doptimize=ReleaseSmall

# Build debug (includes debug info, much larger)
zig build
```

### Build Output

- Binary: `zig-out/bin/mbed-blinky.bin` (~112 bytes with ReleaseSmall)
- ELF: `zig-out/bin/firmware` (for debugging)

## Flashing

The build system auto-detects the mbed device at `/run/media/$USER/MBED`:

```bash
zig build flash -Doptimize=ReleaseSmall
```

Or manually:
```bash
cp zig-out/bin/mbed-blinky.bin /run/media/$USER/MBED/
sync
```

Press the reset button on the board to run the new code.

## Expected Behavior

All 4 LEDs blink together at approximately 1Hz.

## Technical Details

- **Target**: `thumb-freestanding-eabi` with Cortex-M3
- **GPIO**: Fast GPIO at base `0x2009C000` (Port 1 at offset `0x20`)
- **LPC1768 Checksum**: Vector table entry 7 is patched so entries 0-7 sum to 0
- **Memory Layout**: 
  - Flash: 0x00000000 (512KB)
  - RAM: 0x10000000 (64KB)

## Resources

- [LPC1768 User Manual](http://www.nxp.com/documents/user_manual/UM10360.pdf)
- [ARM Cortex-M3 Technical Reference](https://developer.arm.com/documentation/ddi0337/e/)
- [Zig Documentation](https://ziglang.org/documentation/0.15.2/)
