const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{try answer1(allocator, input), try answer2(allocator, input)});
}

const Range = struct {
    start: u64,
    end: u64,
};

fn parse(allocator: std.mem.Allocator, input: []const u8) !std.ArrayList(Range) {
    var it = std.mem.tokenizeAny(u8, input, ",\n-");
    var list = std.ArrayList(Range).empty;
    while (it.next()) |start_str| {
        const end_str = it.next().?;
        const start = try std.fmt.parseInt(u64, start_str, 10);
        const end = try std.fmt.parseInt(u64, end_str, 10);

        try list.append(allocator, Range{.start = start, .end = end});
    }

    return list;
}

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var ranges = try parse(allocator, input);
    defer ranges.deinit(allocator);

    var acc: u64 = 0;
    for (ranges.items) |range| {
        for (range.start..(range.end + 1)) |number| {
            const digits: u32 = @as(u32, @intCast(std.math.log10(number))) + 1;
            if (digits % 2 == 1) {
                continue;
            }
            const discriminant = try std.math.powi(u64, 10, @divTrunc(digits, 2));
            if (@divTrunc(number, discriminant) == @mod(number, discriminant)) {
                acc += number;
            }
        }
    }

    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var ranges = try parse(allocator, input);
    defer ranges.deinit(allocator);

    var acc: u64 = 0;
    for (ranges.items) |range| {
        for (range.start..(range.end + 1)) |number| {
            const digits: u64 = @as(u64, @intCast(std.math.log10(number))) + 1;
            outer: for (2..(digits + 1)) |power| {
                if (digits % power != 0) continue;

                const discriminant = try std.math.powi(u64, 10, @divTrunc(digits, power));
                const pattern = number % discriminant;
                var remaining_number = number / discriminant;
                while (remaining_number != 0) : (remaining_number = remaining_number / discriminant) {
                    const section = remaining_number % discriminant;
                    if (pattern != section) continue :outer;
                }

                acc += number;
                break;
            }
        }
    }

    return acc;
}
