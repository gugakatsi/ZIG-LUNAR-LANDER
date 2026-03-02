// star-back-anim.zig
// star-cosmetic spread with noise, given w,h covers it, anims with opt
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const RendererData = renderer.renderer.RendererData;
const RenderCircle = renderer.renderer.RendererCircle;
const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const math = renderer.math;
const Noise2D = renderer.noise2D.Noise2D;

const StarObject = @import("./star-cosmetic.zig").StarCosmeticObj;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const MathHelper = renderer.math.MathHelper;

// TODO: StarBackgroundObj::FIX intCast issues here and in terrain
pub const StartBackgroundAnimationObj = struct {
    rendererQueue: *RendererQueue,

    x: i32,
    y: i32,
    w: i32,
    h: i32,
    r: f32 = 35.0,
    debug: bool = true,

    allocator: std.mem.Allocator = undefined,
    stars: std.ArrayList(StarObject) = .empty,

    pub fn init(self: *StartBackgroundAnimationObj, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        self.stars = .empty;

        const cellSize: i32 = 32;

        const cellsX = @divFloor(self.w, cellSize) + 1;
        const cellsY = @divFloor(self.h, cellSize) + 1;

        var cx: i32 = 0;
        while (cx < cellsX) : (cx += 1) {
            var cy: i32 = 0;
            while (cy < cellsY) : (cy += 1) {
                const h = Noise2D.hash2(cx, cy);

                if (h > 0.985) { // density control

                    const offset_x = @as(i32, @intFromFloat(Noise2D.hash2(cx + 17, cy + 23)));
                    const offset_y = @as(i32, @intFromFloat(Noise2D.hash2(cx + 57, cy + 91)));

                    const star_x =
                        @as(i32, cx) * cellSize +
                        offset_x * cellSize;

                    const star_y =
                        @as(i32, cy) * cellSize +
                        offset_y * cellSize;

                    // TODO: Randomize twwen start
                    const res = try MathHelper.randomFloatRange(0.1, 1.0);
                    try self.stars.append(self.allocator, StarObject{
                        .rendererQueue = self.rendererQueue,
                        .x = star_x,
                        .y = star_y,
                        .r = self.r,
                        .debug = self.debug,
                        .tweenRes = res,
                    });
                }
            }
        }
    }

    pub fn deinit(self: *StartBackgroundAnimationObj) void {
        self.stars.deinit(self.allocator);
    }

    pub fn update(self: *StartBackgroundAnimationObj, dt: f32) !void {
        for (self.stars.items) |*starObj| {
            starObj.update(dt);
        }
    }

    // TODO maybe in each deinit we include such frees of such objs?
    pub fn render(self: *StartBackgroundAnimationObj) !void {
        for (self.stars.items) |starObj| {
            try starObj.render();
        }
    }
};

// test "star generation is deterministic" {
//     const allocator = std.testing.allocator;

//     var a = StartBackgroundAnimationObj{
//         .x = 0,
//         .y = 0,
//         .w = 800,
//         .h = 600,
//         .allocator = allocator,
//         .stars = undefined,
//     };

//     var b = a;

//     try a.init(allocator);
//     try b.init(allocator);

//     try std.testing.expectEqual(a.stars.items.len, b.stars.items.len);

//     for (a.stars.items, 0..) |star, i| {
//         try std.testing.expectEqual(star.x, b.stars.items[i].x);
//         try std.testing.expectEqual(star.y, b.stars.items[i].y);
//     }

//     a.deinit();
//     b.deinit();
// }

// test "stars stay within width and height" {
//     const allocator = std.testing.allocator;

//     var bg = StartBackgroundAnimationObj{
//         .x = 0,
//         .y = 0,
//         .w = 500,
//         .h = 400,
//         .allocator = allocator,
//         .stars = undefined,
//     };

//     try bg.init(allocator);

//     for (bg.stars.items) |star| {
//         try std.testing.expect(star.x >= 0);
//         try std.testing.expect(star.y >= 0);
//         try std.testing.expect(star.x <= bg.w + 32);
//         try std.testing.expect(star.y <= bg.h + 32);
//     }

//     bg.deinit();
// }

// test "small area works" {
//     const allocator = std.testing.allocator;

//     var bg = StartBackgroundAnimationObj{
//         .x = 0,
//         .y = 0,
//         .w = 1,
//         .h = 1,
//         .allocator = allocator,
//         .stars = undefined,
//     };

//     try bg.init(allocator);
//     bg.deinit();
// }

// test "render returns correct count" {
//     const allocator = std.testing.allocator;

//     var bg = StartBackgroundAnimationObj{
//         .x = 0,
//         .y = 0,
//         .w = 300,
//         .h = 300,
//         .allocator = allocator,
//         .stars = undefined,
//     };

//     try bg.init(allocator);

//     const rendered = try bg.render();
//     defer allocator.free(rendered);

//     try std.testing.expectEqual(bg.stars.items.len, rendered.len);

//     bg.deinit();
// }

// test "no duplicate stars" {
//     const allocator = std.testing.allocator;

//     var bg = StartBackgroundAnimationObj{
//         .x = 0,
//         .y = 0,
//         .w = 800,
//         .h = 600,
//         .allocator = allocator,
//     };

//     try bg.init(allocator);
//     defer bg.deinit(); // <-- Free the stars when test ends

//     const items = bg.stars.items;
//     for (items, 0..) |a, i| {
//         if (i + 1 >= items.len) break;

//         for (items[i + 1 ..]) |b| {
//             try std.testing.expect(!(a.x == b.x and a.y == b.y));
//         }
//     }

//     bg.deinit();
// }
