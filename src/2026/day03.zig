const std = @import("std");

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

const testInput =
    \\#...#..
    \\.......
    \\..#...#
    \\.......
    \\#...#..
    \\.......
    \\..#...#
;
