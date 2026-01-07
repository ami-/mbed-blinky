const VectorFn = *const fn () callconv(.c) void;
const VectorFnNoReturn = *const fn () callconv(.c) noreturn;

const VectorTable = extern struct {
    initial_sp: u32,
    reset: VectorFnNoReturn,
    nmi: VectorFn,
    hard_fault: VectorFn,
    mem_manage: VectorFn,
    bus_fault: VectorFn,
    usage_fault: VectorFn,
    checksum: u32,
    reserved2: u32,
    reserved3: u32,
    reserved4: u32,
    svcall: VectorFn,
    debug_monitor: VectorFn,
    reserved5: u32,
    pendsv: VectorFn,
    systick: VectorFn,
};

/// LPC1768 Fast GPIO Port
fn Gpio(comptime port: u32) type {
    const base: u32 = 0x2009C000 + (port * 0x20);

    return struct {
        pub const dir: *volatile u32 = @ptrFromInt(base + 0x00);
        pub const set: *volatile u32 = @ptrFromInt(base + 0x18);
        pub const clr: *volatile u32 = @ptrFromInt(base + 0x1C);
    };
}

const Led = struct {
    const port = Gpio(1);
    const ALL: u32 = 0x00B40000;
    const PINS = [_]u32{
        1 << 18, // LED1 - P1.18
        1 << 20, // LED2 - P1.20
        1 << 21, // LED3 - P1.21
        1 << 23, // LED4 - P1.23
    };
};

fn defaultHandler() callconv(.c) void {
    while (true) {}
}

// Checksum is patched after build so that sum of entries 0-7 = 0 (LPC1768 requirement)
export const vector_table linksection(".isr_vector") = VectorTable{
    .initial_sp = 0x10008000, // Top of 32KB main SRAM
    .reset = _start,
    .nmi = defaultHandler,
    .hard_fault = defaultHandler,
    .mem_manage = defaultHandler,
    .bus_fault = defaultHandler,
    .usage_fault = defaultHandler,
    .checksum = 0,
    .reserved2 = 0,
    .reserved3 = 0,
    .reserved4 = 0,
    .svcall = defaultHandler,
    .debug_monitor = defaultHandler,
    .reserved5 = 0,
    .pendsv = defaultHandler,
    .systick = defaultHandler,
};

export fn _start() callconv(.c) noreturn {
    Led.port.dir.* = Led.ALL;

    while (true) {
        for (Led.PINS) |pin| {
            Led.port.set.* = pin;
            var i: u32 = 0;
            while (i < 1000000) : (i += 1) {
                asm volatile ("nop");
            }
            Led.port.clr.* = pin;
        }
    }
}
