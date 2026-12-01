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
    return first_three(allocator, input, Node.greater_than);
}

fn answer2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    return first_three(allocator, input, Node.less_than);
}

const Node = struct {
    value: u64,
    position: usize,

    fn greater_than(_: void, a: Node, b: Node) std.math.Order {
        return switch (std.math.order(b.position, a.position)) {
            .eq => std.math.order(b.value, a.value),
            else => |o| o,
        };
    }

    fn less_than(_: void, a: Node, b: Node) std.math.Order {
        return switch (std.math.order(a.position, b.position)) {
            .eq => std.math.order(a.value, b.value),
            else => |o| o,
        };
    }
};

fn parse(alloc: std.mem.Allocator, input: []const u8) !std.ArrayList(u64) {
    var list: std.ArrayList(u64) = .empty;
    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line| {
        const val = try std.fmt.parseUnsigned(u64, line, 10);
        try list.append(alloc, val);
    }
    return list;
}

fn first_three(allocator: std.mem.Allocator, input: []const u8, comparator: fn (_void: void, a: Node, b: Node) std.math.Order) !u64 {
    var list = try parse(allocator, input);
    defer list.deinit(allocator);

    var map: std.AutoHashMap(u64, Node) = .init(allocator);
    for (list.items) |elem| {
        const result = try map.getOrPut(elem);
        const node_ptr = result.value_ptr;
        if (result.found_existing) {
            node_ptr.position += 1;
        } else {
            node_ptr.* = .{
                .position = 0,
                .value = elem,
            };
        }
    }

    var pq: std.PriorityQueue(Node, void, comparator) = .empty;
    defer pq.deinit(allocator);
    var iter = map.iterator();
    while (iter.next()) |entry| {
        try pq.push(allocator, entry.value_ptr.*);
    }

    return pq.pop().?.value * pq.pop().?.value * pq.pop().?.value;
}
