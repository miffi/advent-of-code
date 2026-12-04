const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{try answer1(allocator, input), try answer2(allocator, input)});
}

fn find_min_length(line: []const u8) usize {
    periods: for (1..line.len + 1) |period| {
        for (0..period) |offset| {
            var char: u8 = '?';
            var index = offset;
            while (index < line.len) : (index += period) {
                const current_char = line[index];
                if (current_char == '?') continue;
                if (char == '?') {
                    char = current_char;
                } else if (char != current_char) {
                    continue :periods;
                }
            }
        } else return period;
    } else unreachable;
}

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    var lines_it = std.mem.tokenizeScalar(u8, input, '\n');
    var acc: u64 = 0;
    while (lines_it.next()) |line| {
        const required_instructions = find_min_length(line);
        acc += required_instructions;
    }
    return acc;
}

const Tape = struct {
    const Self = @This();

    data: []const u8,
    separators: []const usize,

    fn init(allocator: std.mem.Allocator, data: []const u8) !Self {
        var separators: std.ArrayList(usize) = .empty;
        errdefer separators.deinit(allocator);
        for (data, 0..) |char, raw| {
            if (char != '\n') continue;
            try separators.append(allocator, raw - separators.items.len);
        }
        return .{
            .data = data,
            .separators = try separators.toOwnedSlice(allocator),
        };
    }

    fn deinit(self: *Self, allocator: std.mem.Allocator) void {
        allocator.free(self.separators);
    }

    fn at(self: Self, index: usize) u8 {
        const skipped = std.sort.upperBound(usize, self.separators, index, struct {
            fn order(a: usize, b: usize) std.math.Order {
                return std.math.order(a, b);
            }
        }.order);
        return self.data[index + skipped];
    }

    fn length(self: Self) usize {
        return self.data.len - self.separators.len;
    }
};

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var line = try Tape.init(allocator, input);
    defer line.deinit(allocator);

    const length = line.length();
    periods: for (1..length + 1) |period| {
        for (0..period) |offset| {
            var char: u8 = '?';
            var index = offset;
            while (index < length) : (index += period) {
                const current_char = line.at(index);
                if (current_char == '?') continue;
                if (char == '?') {
                    char = current_char;
                } else if (char != current_char) {
                    continue :periods;
                }
            }
        } else return period;
    } else unreachable;
}
