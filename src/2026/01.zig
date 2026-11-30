const std = @import("std");
const aoc = @import("../aoc.zig");

pub fn solve(puzzle: *aoc.Puzzle(2026, 1)) !void {
    _ = puzzle;
}

test {
    const input =
        \\
    ;
    var puzzle = aoc.Puzzle(2026, 1){ .io = std.testing.io, .allocator = std.testing.allocator, .raw_input = input };
    try solve(&puzzle);

    try std.testing.expectEqual(0, puzzle.part_one);
    try std.testing.expectEqual(0, puzzle.part_two);
}

