const std = @import("std");
const aoc = @import("../aoc.zig");

pub fn solve(puzzle: *aoc.Puzzle(2026, 1)) !void {
    var counter: std.array_hash_map.Auto(i32, i32) = .empty;
    defer counter.deinit(puzzle.allocator);

    var it = puzzle.lines();
    while (it.next()) |line| {
        const entry = try counter.getOrPutValue(puzzle.allocator, try line.toInt(i32), 0);
        entry.value_ptr.* += 1;
    }
    counter.sort(struct {
        values: []const i32,
        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.values[a] < ctx.values[b];
        }
    }{ .values = counter.values() });

    const keys = counter.keys();
    puzzle.part_one = 1;
    for (keys[keys.len - 3 ..]) |k| puzzle.part_one *= k;

    puzzle.part_two = 1;
    for (keys[0..3]) |k| puzzle.part_two *= k;
}

test {
    const input =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;
    var puzzle = aoc.Puzzle(2026, 1){ .io = std.testing.io, .allocator = std.testing.allocator, .raw_input = input };
    try solve(&puzzle);

    try std.testing.expectEqual(186276, puzzle.part_one);
    try std.testing.expectEqual(193050, puzzle.part_two);
}

