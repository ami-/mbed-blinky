const std = @import("std");

// LPC1768 Peripheral Base Addresses
const PERIPHERAL_BASE: u32 = 0x40000000;
const APB0_BASE: u32 = PERIPHERAL_BASE;
const APB1_BASE: u32 = PERIPHERAL_BASE + 0x20000;
const AHB_BASE: u32 = PERIPHERAL_BASE + 0x80000;

// System Control Registers
const SCB_BASE: u32 = 0xE000E000;
const SYSTICK_BASE: u32 = SCB_BASE + 0x0010;

// LPC1768 Peripheral Register Offsets
const GPIO_BASE: u32 = AHB_BASE + 0x9C000;

// LED Pin Definitions (from mbed LPC1768 board)
// LED1 = P1.18, LED2 = P1.20, LED3 = P1.21, LED4 = P1.23
pub const LED_PINS = struct {
    pub const LED1: u5 = 18; // P1.18
    pub const LED2: u5 = 20; // P1.20
    pub const LED3: u5 = 21; // P1.21
    pub const LED4: u5 = 23; // P1.23
};

// GPIO Port 1 Registers (since our LEDs are on port 1)
pub const GPIO1 = struct {
    // Register offsets from GPIO_BASE + (port * 0x20)
    const BASE: u32 = GPIO_BASE + 0x20;

    // Fast GPIO registers
    const FIODIR: *volatile u32 = @ptrFromInt(BASE + 0x00); // Direction register
    const FIOPIN: *volatile u32 = @ptrFromInt(BASE + 0x0C); // Pin value register
    const FIOSET: *volatile u32 = @ptrFromInt(BASE + 0x18); // Set register
    const FIOCLR: *volatile u32 = @ptrFromInt(BASE + 0x1C); // Clear register
};

// System Timer (SysTick)
pub const SysTick = struct {
    const CTRL: *volatile u32 = @ptrFromInt(SYSTICK_BASE + 0x00); // Control and status
    const LOAD: *volatile u32 = @ptrFromInt(SYSTICK_BASE + 0x04); // Reload value
    const VAL: *volatile u32 = @ptrFromInt(SYSTICK_BASE + 0x08); // Current value
    const CALIB: *volatile u32 = @ptrFromInt(SYSTICK_BASE + 0x0C); // Calibration value

    // Control register bits
    pub const ENABLE: u32 = 1 << 0;
    pub const TICKINT: u32 = 1 << 1;
    pub const CLKSOURCE: u32 = 1 << 2;
    pub const COUNTFLAG: u32 = 1 << 16;
};

// System Control Block
pub const SCB = struct {
    const BASE: u32 = SCB_BASE;
    const CPACR: *volatile u32 = @ptrFromInt(BASE + 0x0088); // Coprocessor Access Control Register
};

// LPC1768 System Control
const LPC_SC_BASE: u32 = PERIPHERAL_BASE;
pub const LPC_SC = struct {
    const PCONSEL: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x0C0); // Power Control for Peripherals Select register
    const PCONP: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x0C4); // Power Control for Peripherals register
    const CLKCFG: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x104); // Clock Source Configuration register
    const PLL0CFG: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x080); // PLL0 Configuration register
    const PLL0CON: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x080); // PLL0 Control register
    const PLL0STAT: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x084); // PLL0 Status register
    const PLL0FEED: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x088); // PLL0 Feed register
    const CCLKCFG: *volatile u32 = @ptrFromInt(LPC_SC_BASE + 0x104); // CPU Clock Configuration register
};

// GPIO Functions
pub fn gpio_init() void {
    // Enable power to GPIO block
    LPC_SC.PCONP.* |= (1 << 15); // PCGPIO bit

    // Configure LED pins as outputs on Port 1
    // Clear bits first, then set them
    const led_mask = (1 << LED_PINS.LED1) | (1 << LED_PINS.LED2) |
        (1 << LED_PINS.LED3) | (1 << LED_PINS.LED4);
    GPIO1.FIODIR.* &= ~@as(u32, led_mask);
    GPIO1.FIODIR.* |= @as(u32, led_mask);
}

pub fn led_set(led_pin: u5, on: bool) void {
    const mask = @as(u32, 1) << led_pin;
    if (on) {
        // Turn LED off (active low on mbed boards)
        GPIO1.FIOCLR.* |= mask;
    } else {
        // Turn LED on
        GPIO1.FIOSET.* |= mask;
    }
}

pub fn led_toggle(led_pin: u5) void {
    const mask = @as(u32, 1) << led_pin;
    if ((GPIO1.FIOPIN.* & mask) != 0) {
        // Pin is high, turn LED off (set low)
        GPIO1.FIOCLR.* |= mask;
    } else {
        // Pin is low, turn LED on (set high)
        GPIO1.FIOSET.* |= mask;
    }
}

// Clock initialization
pub fn init_clock() void {
    // For now, use internal RC oscillator
    // In a more complete implementation, we would configure the PLL
    // for the full 100MHz CPU clock

    // Ensure main oscillator is not used
    LPC_SC.CLKCFG.* = 0; // Select internal RC oscillator
}

// Delay functions using SysTick
var delay_initialized = false;

pub fn delay_init() void {
    // Configure SysTick for 1ms interrupts
    // Assuming CPU clock is around 4MHz (internal RC oscillator)
    const reload_value = 4000; // 4MHz / 1000 = 4000 for 1ms

    SysTick.LOAD.* = reload_value - 1;
    SysTick.VAL.* = 0;
    SysTick.CTRL.* = SysTick.ENABLE | SysTick.TICKINT | SysTick.CLKSOURCE;

    delay_initialized = true;
}

// External SysTick counter from startup.zig
extern var systick_count: u32;

pub fn delay_ms(ms: u32) void {
    if (!delay_initialized) {
        delay_init();
    }

    const start_count = systick_count;
    while ((systick_count - start_count) < ms) {
        // Wait
        asm volatile ("nop");
    }
}
