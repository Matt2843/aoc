const std = @import("std");
const Io = std.Io;

pub fn Puzzle(comptime year: u32, comptime day: u32) type {
    return struct {
        const Self = @This();

        part_one: i64 = 0,
        part_two: i64 = 0,

        io: std.Io,
        allocator: std.mem.Allocator,
        raw_input: []const u8,

        /// Caches the puzzle_input in .aoc_cache
        pub fn init(io: std.Io, allocator: std.mem.Allocator) !Self {
            const input = try getInput(io, allocator, year, day);
            return .{ .io = io, .allocator = allocator, .raw_input = input };
        }

        pub fn deinit(self: *Self) void {
            self.allocator.free(self.raw_input);
        }

        pub fn print(self: Self, ms: i64) !void {
            const bold_green = "\x1b[1;34m";
            const bold_red = "\x1b[1;31m";
            const reset = "\x1b[0m";
            var msbuf: [100]u8 = undefined;
            const ms_txt = try std.fmt.bufPrint(&msbuf, "{s}{d:0>3}{s}", .{
                if (ms > 50) bold_red else "",
                @as(u64, @intCast(ms)),
                reset,
            });
            var buf: [1024]u8 = undefined;
            var text: []u8 = undefined;
            if (self.part_two > 0) {
                text = try std.fmt.bufPrint(&buf, "{d}", .{self.part_two});
                std.debug.print(
                    "[{d}/{d:0>2}.zig ({s} ms)]: one={d} two={s}{d}{s}\n",
                    .{ year, day, ms_txt, self.part_one, bold_green, self.part_two, reset },
                );
            } else {
                text = try std.fmt.bufPrint(&buf, "{d}", .{self.part_one});
                std.debug.print(
                    "[{d}/{d:0>2}.zig ({s} ms)]: one={s}{d}{s} two={d}\n",
                    .{ year, day, ms_txt, bold_green, self.part_one, reset, self.part_two },
                );
            }
        }

        pub fn dump(self: Self) void {
            std.debug.print("{s}\n", .{self.trimmedInput()});
        }

        pub fn trimmedInput(self: Self) []const u8 {
            return std.mem.trim(u8, self.raw_input, &std.ascii.whitespace);
        }

        pub fn line(self: Self) Line {
            return .{ .raw = self.trimmedInput() };
        }

        pub fn lines(self: Self) LineIterator {
            return LineIterator.init(self.raw_input);
        }

        pub fn ints(self: Self, comptime T: type) IntIterator(T) {
            return IntIterator(T).init(self.trimmedInput());
        }
    };
}

fn getInput(io: std.Io, allocator: std.mem.Allocator, year: u32, day: u32) ![]u8 {
    var cachebuf: [256]u8 = undefined;
    const path = try std.fmt.bufPrint(&cachebuf, ".aoc_cache/{d}/{d}.in", .{ year, day });
    if (readCache(io, allocator, path)) |b| return b;
    var urlbuf: [64]u8 = undefined;
    const url = try std.mem.print(&urlbuf, "https://adventofcode.com/{d}/day/{d}/input", .{ year, day });
    const data = try fetchData(io, allocator, url);
    try writeCache(io, .cwd(), path, data);
    return data;
}

fn fetchData(io: std.Io, allocator: std.mem.Allocator, url: []const u8) ![]u8 {
    var sesbuf: [128]u8 = undefined;
    const session = std.Io.Dir.cwd().readFile(io, ".aoc_session", &sesbuf) catch return error.MissingAocSession;

    if (session.len != 128)
        return error.InvalidAocSession;

    var client = std.http.Client{ .io = io, .allocator = allocator };
    defer client.deinit();

    var writer = std.Io.Writer.Allocating.init(allocator);
    errdefer writer.deinit();
    const result = try client.fetch(.{
        .location = .{ .url = url },
        .privileged_headers = &[_]std.http.Header{
            .{ .name = "Cookie", .value = "session=" ++ session[0..128] },
        },
        .response_writer = &writer.writer,
    });
    if (result.status != .ok)
        return error.AdventOfCodeNetworkError;
    return writer.toOwnedSlice();
}

fn readCache(io: std.Io, allocator: std.mem.Allocator, sub_path: []const u8) ?[]u8 {
    return std.Io.Dir.cwd().readFileAlloc(io, sub_path, allocator, .unlimited) catch return null;
}

fn writeCache(io: std.Io, dir: std.Io.Dir, sub_path: []const u8, data: []const u8) !void {
    var file = try dir.createFileAtomic(io, sub_path, .{ .make_path = true, .replace = true });
    defer file.deinit(io);
    try file.file.writeStreamingAll(io, data);
    try file.replace(io);
}

pub const LineIterator = struct {
    const Self = @This();

    buffer: []const u8,
    index: ?usize,

    pub fn init(bytes: []const u8) Self {
        return .{ .buffer = bytes, .index = if (bytes.len == 0) null else 0 };
    }

    pub fn next(self: *LineIterator) ?Line {
        const start = self.index orelse return null;
        const end = std.mem.indexOfAnyPos(u8, self.buffer, start, "\r\n") orelse {
            self.index = null;
            return .{ .raw = self.buffer[start..] };
        };
        var next_index = end + 1;
        if (self.buffer[end] == '\r' and next_index < self.buffer.len and self.buffer[next_index] == '\n') {
            next_index += 1;
        }
        self.index = if (next_index == self.buffer.len) null else next_index;
        return .{ .raw = self.buffer[start..end] };
    }

    pub fn peek(self: *LineIterator) ?Line {
        var copy = self.*;
        return copy.next();
    }
};

pub const Line = struct {
    const Self = @This();

    raw: []const u8,

    pub fn tokenize(self: Self, delimiters: []const u8, comptime delimiter_type: std.mem.DelimiterType) TokenIterator(delimiter_type) {
        const trimmed = std.mem.trim(u8, self.raw, &std.ascii.whitespace);
        const iterator = switch (delimiter_type) {
            .scalar => blk: {
                if (delimiters.len != 1) @panic("scalar tokenizer requires exactly one delimiter byte");
                break :blk std.mem.tokenizeScalar(u8, trimmed, delimiters[0]);
            },
            .any => std.mem.tokenizeAny(u8, trimmed, delimiters),
            .sequence => std.mem.tokenizeSequence(u8, trimmed, delimiters),
        };
        return .{ .iterator = iterator };
    }

    pub fn toInt(self: Self, comptime T: type) !T {
        return try std.fmt.parseInt(T, self.raw, 10);
    }

    pub fn chars(self: Self) CharIterator {
        return .{ .buffer = self.raw };
    }

    pub fn dump(self: Self) void {
        std.debug.print("{s}\n", .{self.raw});
    }
};

pub fn TokenIterator(delimiter_type: std.mem.DelimiterType) type {
    return struct {
        iterator: std.mem.TokenIterator(u8, delimiter_type),

        pub fn collectChars(self: *TokenIterator(delimiter_type), allocator: std.mem.Allocator) ![]const u8 {
            var al = try std.ArrayList(u8).initCapacity(allocator, 100);
            defer al.deinit(allocator);
            while (self.nextChar()) |c| try al.append(allocator, c);
            return try al.toOwnedSlice(allocator);
        }

        pub fn nextChar(self: *TokenIterator(delimiter_type)) ?u8 {
            if (self.iterator.peek() == null) return null;
            return self.iterator.next().?[0];
        }

        pub fn nextLine(self: *TokenIterator(delimiter_type)) ?Line {
            if (self.iterator.peek() == null) return null;
            return .{ .raw = self.iterator.next().? };
        }

        pub fn nextInt(self: *TokenIterator(delimiter_type), comptime T: type) ?T {
            if (self.iterator.peek() == null) return null;
            return std.fmt.parseInt(T, self.iterator.next().?, 10) catch unreachable;
        }

        pub fn nextFloat(self: *TokenIterator(delimiter_type), comptime T: type) ?T {
            if (self.iterator.peek() == null) return null;
            return std.fmt.parseFloat(T, self.iterator.next().?) catch unreachable;
        }
    };
}

pub const CharIterator = struct {
    buffer: []const u8,
    index: usize = 0,

    pub fn next(self: *CharIterator) ?u8 {
        if (self.index >= self.buffer.len) return null;
        defer self.index += 1;
        return self.buffer[self.index];
    }

    pub fn nextInt(self: *CharIterator, comptime T: type) ?T {
        if (self.index >= self.buffer.len) return null;
        defer self.index += 1;
        return std.fmt.parseInt(T, self.buffer[self.index .. self.index + 1], 10) catch unreachable;
    }

    pub fn collect(self: *CharIterator) []const u8 {
        const remaining = self.buffer[self.index..];
        self.index = self.buffer.len;
        return remaining;
    }
};

pub fn IntIterator(comptime T: type) type {
    return struct {
        const Self = @This();

        iterator: std.mem.SplitIterator(u8, .any),

        pub fn init(bytes: []const u8) Self {
            return .{ .iterator = std.mem.splitAny(u8, bytes, "\n") };
        }

        pub fn initDelimiters(bytes: []const u8, delimiters: []const u8) Self {
            return .{ .iterator = std.mem.splitAny(u8, bytes, delimiters) };
        }

        pub fn next(self: *Self) !?T {
            if (self.iterator.next()) |s| return try std.fmt.parseInt(T, std.mem.trimEnd(u8, s, "\r"), 10);
            return null;
        }

        pub fn sum(self: *Self) !T {
            var res: T = 0;
            while (try self.next()) |i| res += i;
            return res;
        }

        pub fn collect(self: *Self, buf: []T) ![]T {
            var i: usize = 0;
            while (try self.next()) |int| : (i += 1) {
                if (i == buf.len) return error.BufferTooSmall;
                buf[i] = int;
            }
            return buf[0..i];
        }
    };
}

