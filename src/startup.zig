// Simple vector table for ARM Cortex-M3
export const isr_vector linksection(".isr_vector") = [_]u32{
    // Initial stack pointer value
    0x10000000 + 0x10000, // Top of stack (end of RAM)
        // Cortex-M3 Exception Vectors
    Reset_Handler, // 1: Reset
    NMI_Handler, // 2: NMI
    HardFault_Handler, // 3: Hard Fault
    0, // 4: MPU Fault
    0, // 5: Bus Fault
    0, // 6: Usage Fault
    0, // 7: Reserved
    0, // 8: Reserved
    0, // 9: Reserved
    0, // 10: Reserved
    0, // 11: SVCall
    0, // 12: Debug Monitor
    0, // 13: Reserved
    0, // 14: PendSV
    SysTick_Handler, // 15: SysTick

    // LPC1768 External Interrupts (simplified)
    0, 0, 0, 0, 0, 0, 0, 0, // Various peripherals
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
};

// Handler functions
export fn Reset_Handler() noreturn {
    // Simple startup - just call main
    main();

    // If main returns, loop forever
    while (true) {}
}

export fn NMI_Handler() void {
    while (true) {}
}

export fn HardFault_Handler() void {
    while (true) {}
}

// System tick counter
export var systick_count: u32 = 0;

export fn SysTick_Handler() void {
    systick_count += 1;
}

// Forward declaration
pub extern fn main() void;
