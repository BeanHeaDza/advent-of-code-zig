const std = @import("std");

pub fn part1(input: []const u8, _: std.mem.Allocator) !u32 {
    // Every item is a 3 digit number, so the number itself is the index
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

    // 200 * 300 * 101
    try std.testing.expectEqual(@as(u32, 6_060_000), result);
}

const testInput =
    \\200
    \\101
    \\300
    \\200
    \\999
    \\300
    \\200
    \\101
    \\300
    \\200
;
