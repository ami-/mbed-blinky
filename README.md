# mbed-blinky - Zig LED Blinker for NXP LPC1768

A bare metal Zig application that blinks the 4 onboard LEDs sequentially on an mbed LPC1768 board.

## Hardware

- **Board**: mbed NXP LPC1768
- **MCU**: NXP LPC1768 (ARM Cortex-M3, 100MHz, 32KB main SRAM, 512KB Flash)
- **LEDs**: 4 user LEDs (LED1-LED4) on pins P1.18, P1.20, P1.21, P1.23 (active HIGH)

## Building

### Prerequisites
- Zig 0.15.2 or later

### Build Commands

```bash
# Show project-specific help
zig build help

# Build release (optimized for size)
zig build -Doptimize=ReleaseSmall

# Build and flash to mbed device
zig build flash -Doptimize=ReleaseSmall

# Show binary size
zig build size -Doptimize=ReleaseSmall
```

### Build Output

- Binary: `zig-out/bin/mbed-blinky.bin`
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

LEDs blink sequentially: LED1 -> LED2 -> LED3 -> LED4 -> repeat.

## Technical Details

- **Target**: `thumb-freestanding-eabi` with Cortex-M3
- **GPIO**: Fast GPIO at base `0x2009C000` (Port 1 at offset `0x20`)
- **LPC1768 Checksum**: Vector table entry 7 is patched so entries 0-7 sum to 0

### Memory Layout

The LPC1768 has **64KB of RAM**, but it is **not contiguous**. It is split across three separate banks:

| Region     | Address      | Size  | Purpose                          |
|------------|--------------|-------|----------------------------------|
| Flash      | `0x00000000` | 512KB | Code storage (.text, .rodata)    |
| Main SRAM  | `0x10000000` | 32KB  | Stack, heap, .data, .bss         |
| AHB SRAM0  | `0x2007C000` | 16KB  | Ethernet buffers (or general)    |
| AHB SRAM1  | `0x20080000` | 16KB  | USB buffers (or general)         |

```text
      LPC1768 MEMORY MAP
      ==================

  0x20084000 +----------------------+
             |      AHB SRAM 1      |  16KB - USB / General
  0x20080000 +----------------------+
             |      AHB SRAM 0      |  16KB - Ethernet / General
  0x2007C000 +----------------------+
             :                      :
             :   --- GAP ---        :  Unmapped address space
             :                      :
  0x10008000 +----------------------+  <-- Stack Pointer (top of Main SRAM)
             |        Stack         |      Grows downward
             |          |           |
             |          v           |
             |                      |
             |          ^           |
             |          |           |
             |        Heap          |      Grows upward
             |----------------------|
             |    .bss (zeroed)     |
             |----------------------|
             |  .data (initialized) |
  0x10000000 +----------------------+
             :                      :
             :   --- GAP ---        :  Unmapped address space
             :                      :
  0x00080000 +----------------------+  <-- End of Flash (512KB)
             |                      |
             |       .rodata        |      Constants, strings
             |                      |
             |----------------------|
             |                      |
             |       .text          |      Code
             |                      |
             |----------------------|
             |    Vector Table      |      First 16 entries (64 bytes)
  0x00000000 +----------------------+
```

> **Note:** The initial Stack Pointer must point to `0x10008000` (top of 32KB Main SRAM),
> NOT `0x10010000`. Setting SP to 64KB offset causes crashes because that address
> falls into the unmapped gap between Main SRAM and AHB SRAM.

## Resources

- [LPC1768 User Manual](http://www.nxp.com/documents/user_manual/UM10360.pdf)
- [ARM Cortex-M3 Technical Reference](https://developer.arm.com/documentation/ddi0337/e/)
- [Zig Documentation](https://ziglang.org/documentation/0.15.2/)
- [mbed Interface Firmware](https://os.mbed.com/handbook/Firmware-LPC1768-LPC11U24) - Update if flashing issues occur
