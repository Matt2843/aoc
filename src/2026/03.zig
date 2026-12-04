const std = @import("std");
const aoc = @import("../aoc.zig");

pub fn solve(puzzle: *aoc.Puzzle(2026, 3)) !void {
    var grid: std.ArrayList([]const u8) = .empty;
    defer grid.deinit(puzzle.allocator);
    var it = puzzle.lines();
    while (it.next()) |line| try grid.append(puzzle.allocator, line.raw);

    for (0..grid.items.len) |r| {
        for (0..grid.items[0].len) |c| {
            if (grid.items[r][c] == '#') {
                for (r + 1..grid.items.len) |down| {
                    if (grid.items[down][c] == '#') {
                        const right = c + (down - r);
                        if (right < grid.items[0].len and grid.items[down][right] == '#' and grid.items[r][right] == '#') {
                            puzzle.part_one += 1;
                            puzzle.part_two += 1;
                        }
                    }
                    for (0..c) |col| {
                        if (grid.items[down][col] == '#') {
                            const dr = down - r;
                            const dc = c - col;

                            const rr = down + dc;
                            const cc = col + dr;

                            if (rr >= 0 and cc >= 0 and rr < grid.items.len and cc < grid.items[0].len) {
                                if (grid.items[rr][cc] != '#') continue;

                                const rrr = rr - dr;
                                const ccc = cc + dc;
                                if (rrr >= 0 and ccc >= 0 and rrr < grid.items.len and ccc < grid.items[0].len) {
                                    if (grid.items[rrr][ccc] == '#')
                                        puzzle.part_two += 1;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

test {
    const input =
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ;
    var puzzle = aoc.Puzzle(2026, 3){ .io = std.testing.io, .allocator = std.testing.allocator, .raw_input = input };
    try solve(&puzzle);

    try std.testing.expectEqual(5, puzzle.part_one);
    try std.testing.expectEqual(6, puzzle.part_two);
}

