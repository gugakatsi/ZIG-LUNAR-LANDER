// terrain-generator.zig
// generates terrain for game with algorithm
const engine = @import("engine");
const std = @import("std");

const MathHelper = engine.math.MathHelper;

pub const Pad = struct {
    x: i32,
    y: i32,
    w: i32,
    bonus: i32,
};

pub const Terrain = struct {
    x1: i32,
    y1: i32,
    x2: i32,
    y2: i32,
    w: i32 = 15,
    isPad: bool,
    bonus: i32,
};

pub fn sortPadsByX(context: void, lhs: Pad, rhs: Pad) bool {
    _ = context;
    return lhs.x < rhs.x;
}

// TODO: 1. partiioniing or feature to connect 2 terrain chunks
pub fn generateTerrain(
    allocator: std.mem.Allocator,
    width: i32,
    segmentWidth: i32,
    height: i32,
    padCount: usize,
    startY: ?i32,
    endY: ?i32,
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

    // Generate pads
    for (0..padCount) |_| {
        const padW = rand.intRangeLessThan(i32, 5, 10);

        const edgeMarginSegments: i32 = 2;
        const minPadX = edgeMarginSegments * segmentWidth;
        const maxPadX = width - edgeMarginSegments * segmentWidth - padW * segmentWidth;

        if (maxPadX <= minPadX) continue;

        const padX = rand.intRangeLessThan(i32, minPadX, maxPadX + 1);
        const padY = @divFloor((height * 3), 10) + rand.intRangeLessThan(i32, 0, @divFloor(height * 5, 10 + 1));

        const bonus: i32 = switch (padW) {
            1 => 25,
            2 => 15,
            3 => 8,
            else => 5,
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

    // Determine starting Y
    var x: i32 = 0;
    var y: i32 = if (startY) |sy| sy else if (endY) |ey| ey else @divFloor(height * 6, 10);
    var pad_idx: usize = 0;

    while (x < width) {
        if (pad_idx < pads.items.len and x >= pads.items[pad_idx].x) {
            const pad = pads.items[pad_idx];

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

        // Random walk: dy -30..30
        var x2 = x + segmentWidth;
        if (x2 > width) x2 = width;
        const dy = rand.intRangeLessThan(i32, -30, 31);
        var y2 = y + dy;

        // Clamp
        if (y2 < @divFloor(height * 2, 10)) y2 = @divFloor(height * 2, 10);
        if (y2 > @divFloor(height * 9, 10)) y2 = @divFloor(height * 9, 10);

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

    // Fix last terrain Y2 if endY is provided (to connect backward chunks)
    if (endY) |ey| {
        const last_idx = terrain.items.len - 1;
        terrain.items[last_idx].y2 = ey;
    }

    return terrain;
}

// For chunks left, right etc... It's sorted by X for collision optimization
pub fn applyOffsets(data: *std.ArrayList(Terrain), dx: i32, dy: i32) void {
    for (data.items) |*t| {
        t.x1 += dx;
        t.y1 += dy;
        t.x2 += dx;
        t.y2 += dy;
    }
}

// test {
//     const allocator = std.testing.allocator;
//     var terrain: std.ArrayList(Terrain) = try generateTerrain(allocator, 700, 15, 800, 3);
//     std.debug.print("TERRAIN {any}", .{terrain.items});
//     defer terrain.deinit(allocator);
//     // std.testing.expect(terrain.items == 1);
// }

// test "generate terrain produces segments within bounds" {
//     const allocator = std.testing.allocator;

//     const width: f32 = 700;
//     const height: f32 = 800;
//     const segmentWidth: f32 = 15;
//     const padCount: usize = 3;

//     var terrain: std.ArrayList(Terrain) = try generateTerrain(allocator, width, segmentWidth, height, padCount);
//     defer terrain.deinit(allocator);

//     // Check that all terrain segments are within bounds
//     for (terrain.items) |seg| {
//         try std.testing.expect((seg.x1 >= 0) and (seg.x2 <= width));
//         try std.testing.expect((seg.y1 >= height * 0.2) and (seg.y1 <= height * 0.9));
//         try std.testing.expect((seg.y2 >= height * 0.2) and (seg.y2 <= height * 0.9));
//     }

//     // Check that all pads are flat
//     for (terrain.items) |seg| {
//         if (seg.isPad) try std.testing.expect(seg.y1 == seg.y2);
//     }

//     // Check continuity: next segment starts where previous ended
//     for (terrain.items, 0..) |seg, idx| {
//         if (idx > 1 and idx < terrain.items.len) {
//             const prev = terrain.items[idx];
//             try std.testing.expect(std.math.approxEqAbs(f32, prev.x2, seg.x1, 11.1));
//         }
//     }
// }

// test "pad bonus is correct" {
//     const allocator = std.testing.allocator;

//     var pads: std.ArrayList(Pad) = .empty;
//     defer pads.deinit(allocator);

//     try pads.append(allocator, Pad{ .x = 0, .y = 100, .w = 1, .bonus = 25 });
//     try pads.append(allocator, Pad{ .x = 20, .y = 120, .w = 2, .bonus = 15 });
//     try pads.append(allocator, Pad{ .x = 50, .y = 150, .w = 3, .bonus = 8 });
//     try pads.append(allocator, Pad{ .x = 80, .y = 200, .w = 4, .bonus = 5 });

//     // Verify bonus matches width
//     for (pads.items) |pad| {
//         const expected_bonus: i8 = switch (pad.w) {
//             1 => 25,
//             2 => 15,
//             3 => 8,
//             else => 5,
//         };
//         try std.testing.expect(pad.bonus == expected_bonus);
//     }
// }
