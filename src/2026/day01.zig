const std = @import("std");

pub fn part1(input: []const u8, _: std.mem.Allocator) !u32 {
    // Every item has at most 3 digits, so the number itself is the index
    var counts: [1000]u16 = @splat(0);
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        const number = try std.fmt.parseInt(u16, line, 10);
        if (number >= counts.len) return error.NumberTooLarge;
        counts[number] += 1;
    }

    var answer: u32 = 1;
    for (0..3) |_| {
        // On a tie the lowest number wins
        const mostCommon = std.mem.indexOfMax(u16, &counts);
        if (counts[mostCommon] == 0) return error.NotEnoughNumbers;
        answer *= @intCast(mostCommon);
        counts[mostCommon] = 0;
    }
    return answer;
}

test "Part 1 example" {
    const result = try part1(testInput, std.testing.allocator);

    // 57 * 43 * 76
    try std.testing.expectEqual(@as(u32, 186276), result);
}

const testInput =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;
