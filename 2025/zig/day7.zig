const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{try answer1(allocator, input), try answer2(allocator, input)});
}

const Field = struct {
    raw: []const u8,

    columns: usize,
    rows: usize,

    fn init(data: []const u8) Field {
        const columns: usize = @intCast(std.mem.findScalar(u8, data, '\n').?);
        const rows = @divTrunc(data.len, columns + 1);
        return Field{
            .raw = data,
            .columns = columns,
            .rows = rows,
        };
    }

    fn at(self: Field, row: usize, column: usize) u8 {
        const index = (self.columns + 1) * row + column;

        return self.raw[@intCast(index)];
    }
};

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    const field = Field.init(input);
    var frontier = std.AutoHashMap(usize, void).init(allocator);
    const start = std.mem.findScalar(u8, input, 'S').?;
    try frontier.put(start, {});

    var row: usize = 2;
    var acc: u64 = 0;
    while (row < field.rows) : (row += 2) {
        var new_frontier = std.AutoHashMap(usize, void).init(allocator);
        defer new_frontier.deinit();

        var frontier_it = frontier.keyIterator();
        while (frontier_it.next()) |beam| {
            if (field.at(row, beam.*) != '^') {
                try new_frontier.put(beam.*, {});
            } else {
                acc += 1;
                try new_frontier.put(beam.* - 1, {});
                try new_frontier.put(beam.* + 1, {});
            }
        }

        std.mem.swap(std.AutoHashMap(usize, void), &frontier, &new_frontier);
    }

    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    const field = Field.init(input);

    const Frontier = std.AutoHashMap(usize, usize);
    var frontier = Frontier.init(allocator);

    const start = std.mem.findScalar(u8, input, 'S').?;
    try frontier.put(start, 1);

    var row: usize = 2;
    while (row < field.rows) : (row += 2) {
        var new_frontier = Frontier.init(allocator);
        defer new_frontier.deinit();

        var frontier_it = frontier.iterator();
        while (frontier_it.next()) |entry| {
            const beam = entry.key_ptr.*;
            const multiverses = entry.value_ptr.*;
            if (field.at(row, beam) != '^') {
                try new_frontier.put(beam, multiverses + (new_frontier.get(beam) orelse 0));
            } else {
                try new_frontier.put(beam - 1, multiverses + (new_frontier.get(beam - 1) orelse 0));
                try new_frontier.put(beam + 1, multiverses + (new_frontier.get(beam + 1) orelse 0));
            }
        }

        std.mem.swap(Frontier, &frontier, &new_frontier);
    }
    
    var acc: u64 = 0;
    var multiverse_it = frontier.valueIterator();
    while (multiverse_it.next()) |multiverse| {
        acc += multiverse.*;
    }

    return acc;
}
