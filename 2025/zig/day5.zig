const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{ try answer1(allocator, input), try answer2(allocator, input) });
}

const FreshCatalog = struct {
    ranges: std.ArrayList(Range),

    const Range = struct {
        start: u64,
        end: u64,

        fn less_than(_: void, a: Range, b: Range) bool {
            return a.start < b.start or (a.start == b.start and a.end < b.end);
        }
    };

    const empty = FreshCatalog{
        .ranges = .empty,
    };

    const Self = @This();

    fn add(self: *Self, allocator: std.mem.Allocator, start: u64, end: u64) !void {
        try self.ranges.append(allocator, Range{.start = start, .end = end});
    }

    fn sort(self: *Self) void {
        std.mem.sort(Range, self.ranges.items, {}, Range.less_than);
    }

    fn contains(self: Self, number: u64) bool {
        for (self.ranges.items) |range| {
            if (range.start <= number and range.end >= number) return true;
        } else return false;
    }
};

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var catalog = FreshCatalog.empty;

    var input_components = std.mem.tokenizeSequence(u8, input, "\n\n");

    var range_lines = std.mem.tokenizeScalar(u8, input_components.next().?, '\n');
    while (range_lines.next()) |range_raw| {
        const hyphen_idx = std.mem.findScalar(u8, range_raw, '-').?;
        const start = try std.fmt.parseInt(u64, range_raw[0..hyphen_idx], 10);
        const end = try std.fmt.parseInt(u64, range_raw[hyphen_idx+1..], 10);
        try catalog.add(allocator, start, end);
    }

    var id_lines = std.mem.tokenizeScalar(u8, input_components.next().?, '\n');
    var acc: u64 = 0;
    while (id_lines.next()) |id_raw| {
        const id = try std.fmt.parseInt(u64, id_raw, 10);
        acc += @intFromBool(catalog.contains(id));
    }

    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var catalog = FreshCatalog.empty;

    var input_components = std.mem.tokenizeSequence(u8, input, "\n\n");

    var range_lines = std.mem.tokenizeScalar(u8, input_components.next().?, '\n');
    while (range_lines.next()) |range_raw| {
        const hyphen_idx = std.mem.findScalar(u8, range_raw, '-').?;
        const start = try std.fmt.parseInt(u64, range_raw[0..hyphen_idx], 10);
        const end = try std.fmt.parseInt(u64, range_raw[hyphen_idx+1..], 10);
        try catalog.add(allocator, start, end);
    }
    catalog.sort();
    std.debug.print("{any}", .{catalog.ranges.items});

    const ranges = catalog.ranges.items;
    var start = ranges[0].start;
    var end = ranges[0].end;
    var acc: u64 = 0;
    for (ranges[1..]) |range| {
        if (range.start <= end) {
            end = @max(range.end, end);
            continue;
        }

        acc += end - start + 1;
        start = range.start;
        end = range.end;
    }
    acc += end - start + 1;
    return acc;
}
