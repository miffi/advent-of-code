const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{ try answer1(allocator, input), try answer2(allocator, input) });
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

        return self.raw[index];
    }
};

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    const field = Field.init(input);

    var acc: u64 = 0;
    for (0..field.rows) |row| {
        const dist_to_end_row = field.rows - row;

        for (0..field.columns) |col| {
            if (field.at(row, col) != '#') continue;

            for (1..dist_to_end_row) |length| {
                acc += @intFromBool((col + length < field.columns) and
                    (field.at(row + length, col) == '#') and
                    (field.at(row, col + length) == '#') and
                    (field.at(row + length, col + length) == '#'));
            }
        }
    }

    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    const field = Field.init(input);

    var acc: u64 = 0;
    for (0..field.rows) |row| {
        const dist_to_end_row = field.rows - row;

        for (0..field.columns) |col| {
            if (field.at(row, col) != '#') continue;

            for (1..dist_to_end_row) |vert| {
                for (0..col + 1) |horiz| {
                    acc += @intFromBool((col + vert < field.columns) and
                        (row + vert + horiz < field.rows) and
                        (field.at(row + vert, col - horiz) == '#') and
                        (field.at(row + horiz, col + vert) == '#') and
                        (field.at(row + vert + horiz, col + vert - horiz) == '#'));
                }
            }
        }
    }

    return acc;
}
