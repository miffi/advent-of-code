const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{ try answer1(allocator, input), try answer2(allocator, input) });
}

const Color = enum(u8) {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,
    fn fromU8(ch: u8) ?Color {
        return switch (ch) {
            'r' => .red,
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            else => null,
        };
    }

    fn length() usize {
        return @typeInfo(Color).@"enum".field_names.len;
    }

    // Circular
    fn previous(self: Color) Color {
        return @fromBackingInt(@intCast(@mod((@as(i9, @backingInt(self)) - 1), @as(i9, @intCast(Color.length())))));
    }

    fn distance_to(self: Color, other: Color) usize {
        const diff: i9 = @as(i9, @backingInt(other)) - @as(i9, @backingInt(self));
        return @intCast(@mod(diff - 1, @as(i9, @intCast(Color.length()))) + 1);
    }
};

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;

    var current: Color = .red;
    var acc: u64 = 0;
    for (input) |ch| {
        const next = Color.fromU8(ch) orelse continue;
        acc += @intCast(current.distance_to(next));
        current = next;
    }

    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var counts = std.AutoHashMap(Color, u16).init(allocator);
    defer counts.deinit();

    for (input) |ch| {
        const color = Color.fromU8(ch) orelse continue;
        if (counts.get(color)) |count| {
            try counts.put(color, count + 1);
        } else {
            try counts.put(color, 1);
        }
    }

    var prev: Color = .red;
    var current = prev;
    var acc: usize = 0;
    for (0..Color.length()) |_| {
        if (counts.get(current)) |count| {
            acc += prev.distance_to(current);
            acc += (count - 1) * 6;
            prev = current;
        }

        current = current.previous();
    }

    return acc;
}
