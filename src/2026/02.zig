const std = @import("std");
const aoc = @import("../aoc.zig");

pub fn solve(puzzle: *aoc.Puzzle(2026, 2)) !void {
    const inst = puzzle.trimmedInput();
    puzzle.part_one = distance(inst);

    const rearranged = try rearrange(puzzle.allocator, inst);
    defer puzzle.allocator.free(rearranged);
    puzzle.part_two = distance(rearranged);
}

fn rearrange(allocator: std.mem.Allocator, inst: []const u8) ![]u8 {
    const inp = try allocator.dupe(u8, inst);
    const reverse_path = "rvbgyo";
    std.mem.sort(u8, inp, {}, struct {
        fn lt(_: void, a: u8, b: u8) bool {
            return std.mem.findScalar(u8, reverse_path, a).? <
                std.mem.findScalar(u8, reverse_path, b).?;
        }
    }.lt);
    return inp;
}

fn distance(inst: []const u8) i64 {
    const path = "roygbv";
    var i: usize = 0;
    const line: aoc.Line = .{ .raw = inst };
    var it = line.chars();
    var res: i64 = 0;
    while (it.next()) |c| {
        while (true) {
            i = (i + 1) % path.len;
            res += 1;
            if (path[i] == c) break;
        }
    }
    return res;
}

test {
    const input =
        \\vrvbvg
    ;
    var puzzle = aoc.Puzzle(2026, 2){ .io = std.testing.io, .allocator = std.testing.allocator, .raw_input = input };
    try solve(&puzzle);

    try std.testing.expectEqual(33, puzzle.part_two);
}

test {
    const input = "vrvbvg";
    const re = try rearrange(std.testing.allocator, input);
    defer std.testing.allocator.free(re);

    try std.testing.expectEqualStrings("rvvvbg", re);
    try std.testing.expectEqual(33, distance(re));
}

