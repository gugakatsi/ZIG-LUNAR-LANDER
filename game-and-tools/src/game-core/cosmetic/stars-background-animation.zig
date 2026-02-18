// star-back-anim.zig
// star-cosmetic spread with noise, given w,h covers it, anims with opt
const std = @import("std");

const renderer = @import("engine");
const RendererData = renderer.renderer.RendererData;
const RenderCircle = renderer.renderer.RendererCircle;
const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const math = renderer.math;

const StarObject = @import("./star-cosmetic.zig").StarCosmeticObj;

pub const StartBackgroundAnimationObj = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    debug: bool = true,

    allocator: std.mem.Allocator,
    stars: std.ArrayList(StarObject) = .empty,
    noise: []math.Vec2,

    pub fn init(self: *StartBackgroundAnimationObj, allocator: std.mem.Allocator) void {
        self.allocator = allocator;

        for (self.noise, 0..) |vec, i| {
            self.stars.items[i].x = vec.x;
            self.stars.items[i].y = vec.y;
        }
    }

    pub fn deinit(self: *StartBackgroundAnimationObj) void {
        self.stars.deinit(self.allocator);
    }

    pub fn update(self: *StartBackgroundAnimationObj, dt: f32) void {
        self.x = self.x;
        std.debug.print("dt {any}", .{dt});
    }

    pub fn render(self: *StartBackgroundAnimationObj) []const RendererData {
        const renderStars: [self.stars.len]RendererData = .{};
        for (self.stars, 0..) |starObj, i| {
            renderStars[i] = starObj.render();
        }
    }
};
