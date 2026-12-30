const std = @import("std");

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
