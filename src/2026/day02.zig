const std = @import("std");

const COLOR_COUNT = 6;

pub fn part1(input: []const u8, _: std.mem.Allocator) !u32 {
    var distance: u32 = 0;
    var last: u8 = try colorIndex('r');
    for (input) |color| {
        const index = try colorIndex(color);
        // Only moves forward, so the same color again is a full lap
        distance += if (index > last) index - last else COLOR_COUNT - last + index;
        last = index;
    }
    return distance;
}

pub fn part2(input: []const u8, _: std.mem.Allocator) !u32 {
    var distance: u32 = 0;
    var seen: [COLOR_COUNT]bool = @splat(false);
    seen[try colorIndex('r')] = true;
    for (input) |color| {
        const index = try colorIndex(color);
        if (seen[index]) {
            distance += COLOR_COUNT;
        } else {
            seen[index] = true;
        }
    }

    // Visit each new color once, in reverse from red (violet first)
    var last: u8 = COLOR_COUNT;
    var index: u8 = COLOR_COUNT - 1;
    while (index > 0) : (index -= 1) {
        if (!seen[index]) continue;
        distance += COLOR_COUNT - last + index;
        last = index;
    }
    return distance;
}

fn colorIndex(color: u8) !u8 {
    return switch (color) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => error.UnknownColor,
    };
}

test "colorIndex" {
    for ("roygbv", 0..) |color, index| {
        try std.testing.expectEqual(index, try colorIndex(color));
    }
    try std.testing.expectError(error.UnknownColor, colorIndex('x'));
}

test "Part 1 example" {
    try std.testing.expectEqual(16, try part1(testInput, std.testing.allocator));
    try std.testing.expectEqual(11, try part1("roygbv", std.testing.allocator));
    try std.testing.expectEqual(30, try part1("vbgyor", std.testing.allocator));
    try std.testing.expectEqual(35, try part1("vvvvvv", std.testing.allocator));
}

test "Part 2 example" {
    try std.testing.expectEqual(25, try part2(testInput, std.testing.allocator));
    try std.testing.expectEqual(31, try part2("roygbv", std.testing.allocator));
    try std.testing.expectEqual(31, try part2("vbgyor", std.testing.allocator));
    try std.testing.expectEqual(35, try part2("vvvvvv", std.testing.allocator));
    try std.testing.expectEqual(32, try part2("rybryb", std.testing.allocator));
    try std.testing.expectEqual(33, try part2("vrvbvg", std.testing.allocator));
    try std.testing.expectEqual(55, try part2("groovyyoyo", std.testing.allocator));
    try std.testing.expectEqual(103, try part2("roygbvroygbvroygbv", std.testing.allocator));
}

const testInput = "obbvb";
