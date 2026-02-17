// star-cosmetic.zig
// - single star object with dimming dependant on option
const renderer = @import("engine");
const RendererData = renderer.renderer.RendererData;
const Color = renderer.color.Color;

pub const StarCosmeticObj = struct {
    x: f32,
    y: f32,
    r: f32,
    transparency: f32 = 1,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render(self: *StarCosmeticObj) []RendererData {
        const color: Color = .{ .r = 255, .g = 255, .b = 255, .a = self.transparency };
        return .{.renderer.renderer.renderer.RendererCircle{
            .x = self.x,
            .y = self.y,
            .r = self.r,
            .rotation = 0,
            .color = color.toRl(),
        }};
    }
};

// Issue #0: importing from engine thing, maybe export as lib after test?
