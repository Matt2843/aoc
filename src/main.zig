const std = @import("std");
const Io = std.Io;

const aoc = @import("aoc");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const io = init.io;
    try aoc.runLast(io, allocator);
}
