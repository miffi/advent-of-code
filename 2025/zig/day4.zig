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
    raw: []u8,

    columns: usize,
    rows: usize,

    fn init(data: []u8) Field {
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

    fn remove(self: Field, row: usize, column: usize) void {
        const index = (self.columns + 1) * row + column;

        self.raw[@intCast(index)] = '.';
    }

    fn adjacencies(self: Field, row: usize, column: usize) u8 {
        var acc: u8 = 0;

        if (row != 0) {
            acc += @intFromBool(self.at(row - 1, column) == '@');
            if (column != 0) {
                acc += @intFromBool(self.at(row - 1, column - 1) == '@');
            }
            if (column != self.columns - 1) {
                acc += @intFromBool(self.at(row - 1, column + 1) == '@');
            }
        }
        if (row != self.rows - 1) {
            acc += @intFromBool(self.at(row + 1, column) == '@');
            if (column != 0) {
                acc += @intFromBool(self.at(row + 1, column - 1) == '@');
            }
            if (column != self.columns - 1) {
                acc += @intFromBool(self.at(row + 1, column + 1) == '@');
            }
        }
        if (column != 0) {
            acc += @intFromBool(self.at(row, column - 1) == '@');
        }
        if (column != self.columns - 1) {
            acc += @intFromBool(self.at(row, column + 1) == '@');
        }

        return acc;
    }
};

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    const copy = try allocator.alloc(u8, input.len);
    std.mem.copyForwards(u8, copy, input);
    defer allocator.free(copy);
    const field = Field.init(copy);
    var acc: u64 = 0;
    for (0..field.rows) |row| {
        for (0..field.columns) |column| {
            if (field.at(row, column) == '.') continue;

            if (field.adjacencies(row, column) < 4) {
                acc += 1;
            }
        }
    }
    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    const copy = try allocator.alloc(u8, input.len);
    std.mem.copyForwards(u8, copy, input);
    defer allocator.free(copy);
    var field = Field.init(copy);

    var acc: u32 = 0;
    var should_redo = true;
    while (should_redo) {
        should_redo = false;
        for (0..field.rows) |row| {
            for (0..field.columns) |column| {
                if (field.at(row, column) == '.') continue;

                if (field.adjacencies(row, column) < 4) {
                    should_redo = true;
                    acc += 1;
                    field.remove(row, column);
                }
            }
        }
    }
    return acc;
}
