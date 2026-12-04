const std = @import("std");
const aoc = @import("aoc.zig");

const puzzles = .{
    .{ .year = 2026, .day = 1, .solve = @import("2026/01.zig").solve },
    .{ .year = 2026, .day = 2, .solve = @import("2026/02.zig").solve },
    .{ .year = 2026, .day = 3, .solve = @import("2026/03.zig").solve },
};

pub fn runLast(io: std.Io, allocator: std.mem.Allocator) !void {
    try runPuzzle(io, allocator, puzzles[puzzles.len - 1]);
}

fn runPuzzle(io: std.Io, allocator: std.mem.Allocator, p: anytype) !void {
    var puzzle: aoc.Puzzle(p.year, p.day) = try .init(io, allocator);
    defer puzzle.deinit();
    const start = std.Io.Clock.awake.now(io);
    try p.solve(&puzzle);
    const elapsed = start.durationTo(std.Io.Clock.awake.now(io));
    try puzzle.print(elapsed.toMilliseconds());
}

test "all" {
    std.testing.refAllDecls(@This());
}
