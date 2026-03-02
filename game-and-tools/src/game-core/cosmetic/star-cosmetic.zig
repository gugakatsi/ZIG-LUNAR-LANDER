// star-cosmetic.zig
// - single star object with dimming dependant on option
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const RendererData = renderer.renderer.RendererData;
const RenderCircle = renderer.renderer.RendererCircle;
const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

pub const StarCosmeticObj = struct {
    rendererQueue: *RendererQueue,

    x: i32,
    y: i32,
    r: f32,
    transparency: u8 = 255,
    tween: Tween = .{
        .start = 1,
        .end = 0.0,
        .duration = 0.5,
        .elapsed = 0.0,
    },
    tweenRes: f32 = 1.0,
    debug: bool = true, // Custom take engine's debug opts as well about lgos probably!?

    pub fn init() void {}

    pub fn update(self: *StarCosmeticObj, dt: f32) void {
        self.tweenRes = self.tween.update(dt);
        if (self.debug == false) {
            self.transparency = @intFromFloat((self.tweenRes * 255));
        }
    }

    pub fn render(self: *const StarCosmeticObj) !void {
        const color: Color = .{ .r = 255, .g = 255, .b = 255, .a = self.transparency };
        // std.debug.print("COLOR {any}", .{color});
        const circle = RenderCircle{ .x = self.x, .y = self.y, .r = self.r, .rotation = 0, .color = color.toRl(), .filled = true };
        const command = RendererCommand{
            .zOrder = 0,
            .data = RendererData{ .circle = circle },
        };
        try self.rendererQueue.push(command);
    }
};

// test "StarCosmeticObj update advances tween" {
//     var star: StarCosmeticObj = .{
//         .x = 0,
//         .y = 0,
//         .r = 5,
//         .tween = Tween{
//             .start = 0.0,
//             .end = 10.0,
//             .duration = 1000.0,
//             .elapsed = 0.0,
//             .loop = true,
//         },
//     };

//     // simulate 500ms update
//     star.update(500.0);
//     const t1 = star.tween.elapsed / star.tween.duration;
//     try std.testing.expect(t1 == 0.5);

//     // simulate another 700ms (looping)
//     star.update(700.0);
//     const t2 = @mod(star.tween.elapsed / star.tween.duration, 1.0);
//     try std.testing.expect(@abs(t2 - 0.2) < 0.0001); // (1200 / 1000) % 1 = 0.2
// }

// test "StarCosmeticObj render returns correct renderer data" {
//     var star: StarCosmeticObj = .{
//         .x = 10,
//         .y = 20,
//         .r = 5,
//         .transparency = 1,
//         .tween = Tween{
//             .start = 0,
//             .end = 10,
//             .duration = 1000,
//             .elapsed = 0,
//             .loop = true,
//         },
//     };

//     const rendered = star.render();
//     // try std.testing.expect(rendered.len == 1);

//     const r = rendered;
//     try std.testing.expect(r.x == 10);
//     try std.testing.expect(r.y == 20);
//     try std.testing.expect(r.r == 5);
//     // try std.testing.expect(r.color.a == 0.5);
// }

// test "StarCosmeticObj tween loops correctly" {
//     var star: StarCosmeticObj = .{
//         .x = 0,
//         .y = 0,
//         .r = 3,
//         .tween = Tween{
//             .start = 0,
//             .end = 100,
//             .duration = 1000,
//             .elapsed = 950,
//             .loop = true,
//         },
//     };

//     // update by 200ms; elapsed = 1150, looped t = 0.15
//     star.update(200.0);
//     const t = @mod(star.tween.elapsed / star.tween.duration, 1.0);
//     try std.testing.expect(@abs(t - 0.15) < 0.0001);
// }
