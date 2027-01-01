const std = @import("std");

// const Days2022 = struct {
//     pub const d01 = @import("./2022/day01.zig");
//     pub const d02 = @import("./2022/day02.zig");
//     pub const d03 = @import("./2022/day03.zig");
//     pub const d04 = @import("./2022/day04.zig");
//     pub const d05 = @import("./2022/day05.zig");
//     pub const d06 = @import("./2022/day06.zig");
//     pub const d07 = @import("./2022/day07.zig");
//     pub const d08 = @import("./2022/day08.zig");
//     pub const d09 = @import("./2022/day09.zig");
//     pub const d10 = @import("./2022/day10.zig");
//     pub const d11 = @import("./2022/day11.zig");
//     pub const d12 = @import("./2022/day12.zig");
//     pub const d13 = @import("./2022/day13.zig");
//     pub const d14 = @import("./2022/day14.zig");
//     pub const d15 = @import("./2022/day15.zig");
// };

// const Days2023 = struct {
//     pub const d01 = @import("./2023/day01.zig");
//     pub const d02 = @import("./2023/day02.zig");
//     pub const d03 = @import("./2023/day03.zig");
//     pub const d04 = @import("./2023/day04.zig");
//     pub const d05 = @import("./2023/day05.zig");
//     pub const d06 = @import("./2023/day06.zig");
//     pub const d07 = @import("./2023/day07.zig");
//     pub const d08 = @import("./2023/day08.zig");
//     pub const d09 = @import("./2023/day09.zig");
//     pub const d10 = @import("./2023/day10.zig");
// };

// const Days2024 = struct {
//     pub const d01 = @import("./2024/day01.zig");
//     pub const d02 = @import("./2024/day02.zig");
//     pub const d03 = @import("./2024/day03.zig");
//     pub const d04 = @import("./2024/day04.zig");
//     pub const d05 = @import("./2024/day05.zig");
//     pub const d06 = @import("./2024/day06.zig");
// };

const Days2026 = struct {
    pub const d01 = @import("./2026/day01.zig");
    pub const d02 = @import("./2026/day02.zig");
    pub const d03 = @import("./2026/day03.zig");
};

const TargetYear = Days2026;
const TARGET_INPUT_DIR = "input/2026";

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var inputDir = try std.Io.Dir.cwd().openDir(io, TARGET_INPUT_DIR, .{});
    defer inputDir.close(io);
    var stdoutWriter: std.Io.File.Writer = .init(.stdout(), io, &.{});
    const stdout = &stdoutWriter.interface;

    inline for (comptime std.meta.declarations(TargetYear)) |declName| {
        const dayNumber = comptime std.fmt.parseInt(u8, declName[1..], 10) catch undefined;
        const fileName = "day" ++ declName[1..] ++ ".txt";
        var arena = std.heap.ArenaAllocator.init(init.gpa);
        defer arena.deinit();
        const buffer = try inputDir.readFileAlloc(io, fileName, arena.allocator(), .unlimited);
        const module = comptime @field(TargetYear, declName);

        const hasPart1 = comptime hasField(module, "part1");
        if (hasPart1) {
            const start = std.Io.Timestamp.now(io, .awake);
            const result = try module.part1(buffer, arena.allocator());
            const outputFormat = comptime switch (@typeInfo(@TypeOf(result))) {
                .pointer => |info| switch (info.size) {
                    .slice => "{s}",
                    else => "{any}",
                },
                else => "{any}",
            };
            const dur = try prettyPrintTimeDiff(start.untilNow(io, .awake).toNanoseconds(), arena.allocator());
            try stdout.print("Day {d} Part 1 ({s}): " ++ outputFormat ++ "\n", .{ dayNumber, dur, result });
        }

        const hasPart2 = comptime hasField(module, "part2");
        if (hasPart2) {
            const start = std.Io.Timestamp.now(io, .awake);
            const result = try module.part2(buffer, arena.allocator());
            const outputFormat = comptime switch (@typeInfo(@TypeOf(result))) {
                .pointer => |info| switch (info.size) {
                    .slice => "{s}",
                    else => "{any}",
                },
                else => "{any}",
            };
            const dur = try prettyPrintTimeDiff(start.untilNow(io, .awake).toNanoseconds(), arena.allocator());
            try stdout.print("Day {d} Part 2 ({s}): " ++ outputFormat ++ "\n", .{ dayNumber, dur, result });
        }
    }
}

fn hasField(comptime T: type, comptime name: []const u8) bool {
    for (std.meta.declarations(T)) |declName| {
        if (std.mem.eql(u8, declName, name)) {
            return true;
        }
    }
    return false;
}

fn prettyPrintTimeDiff(nanoDiff: i128, allocator: std.mem.Allocator) ![]const u8 {
    var floatDiff = std.math.lossyCast(f64, nanoDiff);

    var output: std.Io.Writer.Allocating = .init(allocator);
    defer output.deinit();
    const writer = &output.writer;

    if (@divFloor(nanoDiff, std.time.ns_per_min) > 0) {
        try writer.print("{}min ", .{@divFloor(nanoDiff, std.time.ns_per_min)});
        try writer.print("{d}s", .{@rem(@ceil(floatDiff / std.time.ns_per_s), std.time.s_per_min)});
        return output.toOwnedSlice();
    }

    // Trim number to only have 3 significant bytes
    try writer.print("{d}", .{floatDiff});

    const exponent = std.math.lossyCast(f64, if (writer.end > 3) writer.end - 3 else 0);
    const denominator = std.math.pow(f64, 10, exponent);
    floatDiff = try std.math.divCeil(f64, floatDiff, denominator);
    floatDiff *= denominator;
    output.clearRetainingCapacity();

    if (@divFloor(floatDiff, std.time.ns_per_s) >= 1) {
        try writer.print("{d}s", .{@ceil(floatDiff / std.time.ns_per_s * 100) / 100});
        return output.toOwnedSlice();
    }
    if (@divFloor(floatDiff, std.time.ns_per_ms) >= 1) {
        try writer.print("{d}ms", .{@ceil(floatDiff / std.time.ns_per_ms * 100) / 100});
        return output.toOwnedSlice();
    }
    if (@divFloor(floatDiff, std.time.ns_per_us) >= 1) {
        try writer.print("{d}us", .{@ceil(floatDiff / std.time.ns_per_us * 100) / 100});
        return output.toOwnedSlice();
    } else {
        try writer.print("{d}ns", .{floatDiff});
    }

    return output.toOwnedSlice();
}

test "prettyPrint minutes" {
    const result = try prettyPrintTimeDiff(std.time.ns_per_ms * 61100, std.testing.allocator);
    defer std.testing.allocator.free(result);
    try std.testing.expectEqualSlices(u8, "1min 2s", result);
}

test "prettyPrint seconds" {
    const result = try prettyPrintTimeDiff(std.time.ns_per_ms * 5111, std.testing.allocator);
    defer std.testing.allocator.free(result);
    try std.testing.expectEqualSlices(u8, "5.12s", result);
}

test "prettyPrint ms" {
    const result = try prettyPrintTimeDiff(std.time.ns_per_us * 15122, std.testing.allocator);
    defer std.testing.allocator.free(result);
    try std.testing.expectEqualSlices(u8, "15.2ms", result);
}

test "prettyPrint us" {
    const result = try prettyPrintTimeDiff(8555, std.testing.allocator);
    defer std.testing.allocator.free(result);
    try std.testing.expectEqualSlices(u8, "8.56us", result);
}

test "prettyPrint ns" {
    const result = try prettyPrintTimeDiff(999, std.testing.allocator);
    defer std.testing.allocator.free(result);
    try std.testing.expectEqualSlices(u8, "999ns", result);
}
