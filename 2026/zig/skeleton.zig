const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{try answer1(allocator, input), try answer2(allocator, input)});
}

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    _ = input;
    return 0;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    _ = input;
    return 0;
}
