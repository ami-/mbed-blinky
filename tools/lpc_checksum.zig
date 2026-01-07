const std = @import("std");

/// LPC1768 Checksum Patcher
/// The LPC1768 bootloader requires that the sum of the first 8 words (32 bytes)
/// of the vector table equals zero. Entry 7 (offset 0x1C) is reserved and used
/// to store the checksum value.
pub fn main() !void {
    var args = std.process.args();
    _ = args.skip(); // skip program name

    const input_path = args.next() orelse {
        std.debug.print("Usage: lpc_checksum <input.bin> <output.bin>\n", .{});
        return error.InvalidArgs;
    };

    const output_path = args.next() orelse {
        std.debug.print("Usage: lpc_checksum <input.bin> <output.bin>\n", .{});
        return error.InvalidArgs;
    };

    // Read input file
    const input_file = try std.fs.cwd().openFile(input_path, .{});
    defer input_file.close();

    const file_size = try input_file.getEndPos();
    if (file_size < 32) {
        std.debug.print("Error: File too small ({d} bytes, need at least 32)\n", .{file_size});
        return error.FileTooSmall;
    }

    const allocator = std.heap.page_allocator;
    const data = try allocator.alloc(u8, file_size);
    defer allocator.free(data);

    _ = try input_file.readAll(data);

    // Calculate checksum
    // Read first 7 words (entries 0-6)
    var sum: u32 = 0;
    for (0..7) |i| {
        const word = std.mem.readInt(u32, data[i * 4 ..][0..4], .little);
        sum +%= word;
    }

    // Checksum is two's complement so sum of entries 0-7 = 0
    const checksum = ~sum +% 1;

    // Write checksum at offset 0x1C (entry 7)
    std.mem.writeInt(u32, data[0x1C..][0..4], checksum, .little);

    // Verify
    var verify_sum: u32 = 0;
    for (0..8) |i| {
        const word = std.mem.readInt(u32, data[i * 4 ..][0..4], .little);
        verify_sum +%= word;
    }

    if (verify_sum != 0) {
        std.debug.print("Error: Checksum verification failed (sum = 0x{X:0>8})\n", .{verify_sum});
        return error.ChecksumFailed;
    }

    // Write output file
    const output_file = try std.fs.cwd().createFile(output_path, .{});
    defer output_file.close();

    try output_file.writeAll(data);

    std.debug.print("Checksum patched: 0x{X:0>8}\n", .{checksum});
    std.debug.print("Output: {s} ({d} bytes)\n", .{ output_path, file_size });
}
