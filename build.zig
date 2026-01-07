const std = @import("std");

pub fn build(b: *std.Build) void {
    const host = b.graph.host;

    const target = b.resolveTargetQuery(.{
        .cpu_arch = .thumb,
        .cpu_model = .{ .explicit = &std.Target.arm.cpu.cortex_m3 },
        .os_tag = .freestanding,
        .abi = .eabi,
    });

    const optimize = b.standardOptimizeOption(.{});

    const checksum_tool = b.addExecutable(.{
        .name = "lpc_checksum",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/lpc_checksum.zig"),
            .target = host,
            .optimize = .Debug,
        }),
    });

    const firmware = b.addExecutable(.{
        .name = "firmware",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    firmware.setLinkerScript(b.path("linker.ld"));

    const bin = firmware.addObjCopy(.{
        .format = .bin,
    });

    const checksum_run = b.addRunArtifact(checksum_tool);
    checksum_run.addFileArg(bin.getOutput());
    const patched_bin = checksum_run.addOutputFileArg("mbed-blinky.bin");

    const install_bin = b.addInstallBinFile(patched_bin, "mbed-blinky.bin");
    b.getInstallStep().dependOn(&install_bin.step);
    b.installArtifact(firmware);

    const flash_cmd = b.addSystemCommand(&.{
        "sh", "-c",
        \\MBED_PATH="/run/media/$USER/MBED"
        \\if [ -d "$MBED_PATH" ]; then
        \\    cp zig-out/bin/mbed-blinky.bin "$MBED_PATH/"
        \\    sync
        \\    echo "[OK] Flashed to mbed device. Press reset."
        \\else
        \\    echo "[FAIL] mbed device not found at $MBED_PATH"
        \\    exit 1
        \\fi
    });
    flash_cmd.step.dependOn(&install_bin.step);

    const flash_step = b.step("flash", "Build and flash to mbed device");
    flash_step.dependOn(&flash_cmd.step);

    const size_cmd = b.addSystemCommand(&.{
        "sh", "-c",
        \\if [ -f "zig-out/bin/mbed-blinky.bin" ]; then
        \\    SIZE=$(stat -c%s "zig-out/bin/mbed-blinky.bin")
        \\    echo "Binary size: $SIZE bytes"
        \\else
        \\    echo "Binary not found. Run 'zig build' first."
        \\fi
    });
    size_cmd.step.dependOn(&install_bin.step);

    const size_step = b.step("size", "Show binary size");
    size_step.dependOn(&size_cmd.step);

    const help_cmd = b.addSystemCommand(&.{
        "sh", "-c",
        \\echo ""
        \\echo "MBED-BLINKY (LPC1768)"
        \\echo ""
        \\echo "Commands:"
        \\echo "  zig build flash    Build and flash to mbed device"
        \\echo "  zig build size     Show binary size"
        \\echo "  zig build help     Show this help"
        \\echo ""
        \\echo "Options:"
        \\echo "  -Doptimize=ReleaseSmall   Build optimized firmware"
        \\echo "  -Doptimize=Debug          Build with debug info (default, large)"
        \\echo ""
        \\echo "Example:"
        \\echo "  zig build flash -Doptimize=ReleaseSmall"
        \\echo ""
    });

    const help_step = b.step("help", "Show project-specific help");
    help_step.dependOn(&help_cmd.step);
}
