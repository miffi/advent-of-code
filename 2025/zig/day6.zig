const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &buf);
    const input = try stdin_reader.interface.allocRemaining(allocator, .unlimited);

    std.debug.print("{d} {d}\n", .{ try answer1(allocator, input), try answer2(allocator, input) });
}

fn add(a: u64, b: u64) u64 {
    return a + b;
}

fn mul(a: u64, b: u64) u64 {
    return a * b;
}

fn answer1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var iterators = std.ArrayList(std.mem.TokenIterator(u8, .scalar)).empty;
    defer iterators.deinit(allocator);
    var line_iter = std.mem.tokenizeScalar(u8, input, '\n');
    while (line_iter.next()) |line| {
        try iterators.append(allocator, std.mem.tokenizeScalar(u8, line, ' '));
    }

    var acc: u64 = 0;
    var iterators_slice = iterators.items;
    while (iterators_slice[iterators_slice.len - 1].next()) |opcode| {
        var op: *const fn (u64, u64) u64 = undefined;
        var problem: u64 = undefined;
        switch (opcode[0]) {
            '+' => {
                op = &add;
                problem = 0;
            },
            '*' => {
                op = &mul;
                problem = 1;
            },
            else => unreachable,
        }

        for (iterators_slice[0 .. iterators_slice.len - 1]) |*iterator| {
            const str = iterator.next().?;
            const int = try std.fmt.parseInt(u64, str, 10);
            problem = op(problem, int);
        }
        acc += problem;
    }
    return acc;
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var line_acc = std.ArrayList([]const u8).empty;
    defer line_acc.deinit(allocator);
    var line_it = std.mem.tokenizeScalar(u8, input, '\n');
    var max_line_length: usize = 0;
    while (line_it.next()) |line| {
        max_line_length = @max(max_line_length, line.len);
        try line_acc.append(allocator, line);
    }

    const nums = try allocator.alloc(u64, max_line_length);
    defer allocator.free(nums);
    @memset(nums, 0);

    const lines = line_acc.items;
    for (lines[0..lines.len - 1]) |line| {
        for (line, 0..) |char, index| {
            if (!std.ascii.isDigit(char)) continue;

            nums[index] *= 10;
            nums[index] += char - '0';
        }
    }
    
    var operand_lists = std.mem.tokenizeScalar(u64, nums, 0);
    var opcodes = std.mem.tokenizeScalar(u8, lines[lines.len - 1], ' ');
    var acc: u64 = 0;
    while (operand_lists.next()) |operands| {
        const opcode = opcodes.next().?;
        var op: *const fn (u64, u64) u64 = undefined;
        var problem: u64 = undefined;
        switch (opcode[0]) {
            '+' => {
                op = &add;
                problem = 0;
            },
            '*' => {
                op = &mul;
                problem = 1;
            },
            else => unreachable,
        }

        for (operands) |operand| {
            problem = op(problem, operand);
        }
        acc += problem;
    }

    return acc;
}
