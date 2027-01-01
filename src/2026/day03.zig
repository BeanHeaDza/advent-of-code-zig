const std = @import("std");

pub fn part1(input: []const u8, allocator: std.mem.Allocator) !u32 {
    var grid = try Grid.parse(input, allocator);
    defer grid.deinit(allocator);

    // Count the squares that have a 1 in all four corners, (x, y) being the top left
    var squares: u32 = 0;
    for (0..grid.size) |y| {
        for (0..grid.size) |x| {
            if (grid.get(y, x) == 0) continue;
            const maxDistance = grid.size - 1 - @max(x, y);
            for (0..maxDistance) |n| {
                const right = x + 1 + n;
                const bottom = y + 1 + n;
                squares += grid.get(y, right) & grid.get(bottom, x) & grid.get(bottom, right);
            }
        }
    }
    return squares;
}

/// Square grid of bits, stored as one flat bit set in row order
const Grid = struct {
    size: usize,
    bits: std.DynamicBitSetUnmanaged,

    fn parse(input: []const u8, allocator: std.mem.Allocator) !Grid {
        const size = std.mem.indexOfScalar(u8, input, '\n') orelse input.len;
        var grid: Grid = .{
            .size = size,
            .bits = try .initEmpty(allocator, size * size),
        };
        errdefer grid.deinit(allocator);

        var lines = std.mem.splitScalar(u8, input, '\n');
        var row: usize = 0;
        while (lines.next()) |line| : (row += 1) {
            if (row >= size or line.len != size) return error.GridNotSquare;
            for (line, 0..) |char, col| {
                switch (char) {
                    '.' => {},
                    '#' => grid.bits.set(row * size + col),
                    else => return error.UnknownCharacter,
                }
            }
        }
        if (row != size) return error.GridNotSquare;
        return grid;
    }

    fn deinit(self: *Grid, allocator: std.mem.Allocator) void {
        self.bits.deinit(allocator);
    }

    fn get(self: Grid, row: usize, col: usize) u1 {
        return @intFromBool(self.bits.isSet(row * self.size + col));
    }
};

test "Grid.parse" {
    var grid = try Grid.parse(testInput, std.testing.allocator);
    defer grid.deinit(std.testing.allocator);

    try std.testing.expectEqual(7, grid.size);
    var lines = std.mem.splitScalar(u8, testInput, '\n');
    var row: usize = 0;
    while (lines.next()) |line| : (row += 1) {
        for (line, 0..) |char, col| {
            try std.testing.expectEqual(@intFromBool(char == '#'), grid.get(row, col));
        }
    }
}

test "Grid.parse rejects bad input" {
    try std.testing.expectError(error.GridNotSquare, Grid.parse("#.", std.testing.allocator));
    try std.testing.expectError(error.GridNotSquare, Grid.parse("#.\n#", std.testing.allocator));
    try std.testing.expectError(error.GridNotSquare, Grid.parse("#.\n..\n..", std.testing.allocator));
    try std.testing.expectError(error.UnknownCharacter, Grid.parse("#.\n.x", std.testing.allocator));
}

test "Part 1 example" {
    try std.testing.expectEqual(2, try part1(testInput, std.testing.allocator));
}

test "Part 1 counts every size" {
    // Four 1x1 steps and one 2x2 step
    try std.testing.expectEqual(5, try part1("###\n###\n###", std.testing.allocator));
}

const testInput =
    \\#...#..
    \\.......
    \\..#...#
    \\.......
    \\#...#..
    \\.......
    \\..#...#
;
