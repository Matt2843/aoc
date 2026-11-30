const std = @import("std");
const aoc = @import("../aoc.zig");

pub fn solve(puzzle: *aoc.Puzzle(2025, 1)) !void {
    var dial: i64 = 50;
    var it = puzzle.lines();
    while (it.next()) |line| {
        const num = try std.fmt.parseInt(i64, line.raw[1..], 10);
        const final = if (line.raw[0] == 'R') @mod(dial + num, 100) else @mod(dial - num, 100);
        if (final == 0) puzzle.part_one += 1;
        for (0..@intCast(num)) |_| {
            dial = if (line.raw[0] == 'R') dial + 1 else dial - 1;
            dial = @mod(dial, 100);
            if (dial == 0) puzzle.part_two += 1;
        }
        std.debug.assert(dial == final);
    }
}

test {
    const input =
        \\L68
        \\L30
        \\R48
        \\L5
        \\R60
        \\L55
        \\L1
        \\L99
        \\R14
        \\L82
    ;
    var puzzle = aoc.Puzzle(2025, 1){ .io = std.testing.io, .allocator = std.testing.allocator, .raw_input = input };
    try solve(&puzzle);
    try std.testing.expectEqual(3, puzzle.part_one);
    try std.testing.expectEqual(6, puzzle.part_two);
}

