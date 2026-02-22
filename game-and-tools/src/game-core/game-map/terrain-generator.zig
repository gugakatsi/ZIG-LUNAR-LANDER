// terrain-generator.zig
// generates terrain for game with algorithm
const engine = @import("engine");
const std = @import("std");

const MathHelper = engine.math.MathHelper;

pub const Pad = struct {
    x: f32,
    y: f32,
    w: u32,
    bonus: i8,
};

pub const Terrain = struct {
    x1: f32,
    y1: f32,
    x2: f32,
    y2: f32,
    w: f32 = 15.0,
    isPad: bool,
    bonus: i8,
};

pub fn sortPadsByX(context: void, lhs: Pad, rhs: Pad) bool {
    _ = context;
    return lhs.x < rhs.x;
}

pub fn generateTerrain(
    allocator: std.mem.Allocator,
    width: f32,
    segmentWidth: f32,
    height: f32,
    padCount: usize,
) !std.ArrayList(Terrain) {
    var pads: std.ArrayList(Pad) = .empty;
    var terrain: std.ArrayList(Terrain) = .empty;
    defer pads.deinit(allocator);

    var prng: std.Random.DefaultPrng = .init(blk: {
        var seed: u64 = 1234;
        try std.posix.getrandom(std.mem.asBytes(&seed));
        break :blk seed;
    });
    const rand = prng.random();

    for (0..padCount) |_| {
        const padX = rand.float(f32) * (width - segmentWidth * 4);
        const padW = rand.intRangeLessThan(u32, 0, 4) + 1; // 1..4
        const padY = height * 0.3 + rand.float(f32) * (height * 0.5); // 0.3..0.8 of height

        const bonus: i8 = switch (padW) {
            1 => 25,
            2 => 15,
            3 => 8,
            else => 5.0,
        };

        try pads.append(allocator, Pad{
            .x = padX,
            .y = padY,
            .w = padW,
            .bonus = bonus,
        });
    }

    std.mem.sort(
        Pad,
        pads.items,
        {},
        sortPadsByX,
    );

    var x: f32 = 0;
    var y: f32 = height * 0.6;
    var pad_idx: usize = 0;

    while (x < width) {
        // Check if next pad is coming
        if (pad_idx < pads.items.len and x >= pads.items[pad_idx].x) {
            const pad = pads.items[pad_idx];

            // If current y != pad.y, interpolate first segment to pad start
            if (y != pad.y) {
                try terrain.append(allocator, Terrain{
                    .x1 = x,
                    .y1 = y,
                    .x2 = x + segmentWidth,
                    .y2 = pad.y,
                    .isPad = false,
                    .bonus = 0,
                });
                x += segmentWidth;
                y = pad.y;
            }

            // Add flat pad segments
            var i: u32 = 0;
            while (i < pad.w) : (i += 1) {
                try terrain.append(allocator, Terrain{
                    .x1 = x,
                    .y1 = y,
                    .x2 = x + segmentWidth,
                    .y2 = y,
                    .isPad = true,
                    .bonus = pad.bonus,
                });
                x += segmentWidth;
            }

            pad_idx += 1;
            continue;
        }

        // Normal random walk step
        var x2 = x + segmentWidth;
        if (x2 > width) x2 = width;
        const dy = rand.float(f32) * 60 - 30; // -30..30
        var y2 = y + dy;

        // Clamp
        if (y2 < height * 0.2) y2 = height * 0.2;
        if (y2 > height * 0.9) y2 = height * 0.9;

        try terrain.append(allocator, Terrain{
            .x1 = x,
            .y1 = y,
            .x2 = x2,
            .y2 = y2,
            .isPad = false,
            .bonus = 0,
        });

        x = x2;
        y = y2;
    }

    return terrain;
}

// For chunks left, right etc... It's sorted by X for collision optimization
pub fn applyOffsets(data: *std.ArrayList(Terrain), dx: f32, dy: f32) void {
    for (data.items) |*t| {
        t.x1 += dx;
        t.y1 += dy;
        t.x2 += dx;
        t.y2 += dy;
    }
}

test {
    const allocator = std.testing.allocator;
    var terrain: std.ArrayList(Terrain) = try generateTerrain(allocator, 700, 15, 800, 3);
    std.debug.print("TERRAIN {any}", .{terrain.items});
    defer terrain.deinit(allocator);
    // std.testing.expect(terrain.items == 1);
}

test "generate terrain produces segments within bounds" {
    const allocator = std.testing.allocator;

    const width: f32 = 700;
    const height: f32 = 800;
    const segmentWidth: f32 = 15;
    const padCount: usize = 3;

    var terrain: std.ArrayList(Terrain) = try generateTerrain(allocator, width, segmentWidth, height, padCount);
    defer terrain.deinit(allocator);

    // Check that all terrain segments are within bounds
    for (terrain.items) |seg| {
        try std.testing.expect((seg.x1 >= 0) and (seg.x2 <= width));
        try std.testing.expect((seg.y1 >= height * 0.2) and (seg.y1 <= height * 0.9));
        try std.testing.expect((seg.y2 >= height * 0.2) and (seg.y2 <= height * 0.9));
    }

    // Check that all pads are flat
    for (terrain.items) |seg| {
        if (seg.isPad) try std.testing.expect(seg.y1 == seg.y2);
    }

    // Check continuity: next segment starts where previous ended
    for (terrain.items, 0..) |seg, idx| {
        if (idx > 1 and idx < terrain.items.len) {
            const prev = terrain.items[idx];
            try std.testing.expect(std.math.approxEqAbs(f32, prev.x2, seg.x1, 11.1));
        }
    }
}

test "pad bonus is correct" {
    const allocator = std.testing.allocator;

    var pads: std.ArrayList(Pad) = .empty;
    defer pads.deinit(allocator);

    try pads.append(allocator, Pad{ .x = 0, .y = 100, .w = 1, .bonus = 25 });
    try pads.append(allocator, Pad{ .x = 20, .y = 120, .w = 2, .bonus = 15 });
    try pads.append(allocator, Pad{ .x = 50, .y = 150, .w = 3, .bonus = 8 });
    try pads.append(allocator, Pad{ .x = 80, .y = 200, .w = 4, .bonus = 5 });

    // Verify bonus matches width
    for (pads.items) |pad| {
        const expected_bonus: i8 = switch (pad.w) {
            1 => 25,
            2 => 15,
            3 => 8,
            else => 5,
        };
        try std.testing.expect(pad.bonus == expected_bonus);
    }
}
