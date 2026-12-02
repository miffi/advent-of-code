const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{try answer1(allocator, input), try answer2(allocator, input)});
}

const Elem = struct {
    value: u8,
    position: usize,
};

/// They're always unique so checking for equality for dedups isn't strictly necessary
fn value_order(_: void, a: Elem, b: Elem) std.math.Order {
    return std.math.order(a.value, b.value);
}

fn position_order(_: void, a: Elem, b: Elem) bool {
    return std.math.order(a.position, b.position) == .lt;
}


fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    var line_it = std.mem.tokenizeScalar(u8, input, '\n');
    var acc: u64 = 0;
    while (line_it.next()) |line| {
        var max: u32 = 0;
        var index: usize = 0;
        for (line[0..line.len - 1], 0..) |char, i| {
            const digit = char - '0';
            if (digit > max) {
                max = digit;
                index = i;
            }
        }

        const joltage: u32 = max * 10;

        max = 0;
        for (line[index + 1..]) |char| {
            const digit = char - '0';
            if (digit > max) {
                max = digit;
            }
        }

        acc += joltage + max;
    }

    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    var line_it = std.mem.tokenizeScalar(u8, input, '\n');
    var acc: u64 = 0;
    while (line_it.next()) |line| {
        var remaining_digits: u32 = 12;
        var next_search: usize = 0;
        var joltage: u64 = 0;
        while (remaining_digits > 0) : (remaining_digits -= 1) {
            var max: u32 = 0;
            for (line[next_search..line.len - (remaining_digits - 1)], next_search..) |char, i| {
                const digit = char - '0';
                if (digit > max) {
                    max = digit;
                    next_search = i + 1;
                }
            }
            joltage *= 10;
            joltage += max;
        }
        acc += joltage;
    }

    return acc;
}
