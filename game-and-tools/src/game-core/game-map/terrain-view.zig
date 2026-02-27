// terrain-view.zig
// taks generated terrain data and displays it, given offset, exposes pads n stuff
const terrainGenerator = @import("./terrain-generator.zig");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererLine = renderer.renderer.RendererLine;

const MathHelper = renderer.math.MathHelper;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const EngineContext = @import("engine").engineContext.EngineContext;

pub const TerrainView = struct {
    rendererQueue: *RendererQueue,

    terrain: terrainGenerator.Terrain,
    w: f32,
    h: f32,
    thickness: f32,
    color: Color,

    offsetX: f32 = 0.0,
    offsetY: f32 = 0.0,

    transparency: u8 = 255,
    tween: Tween = .{
        .start = 1,
        .end = 0.0,
        .duration = 1000.0,
        .elapsed = 0.0,
    },
    tweenRes: f32 = 1.0,

    animating: bool = false,
    debug: bool = false,

    pub fn init() void {}

    pub fn update(self: *TerrainView, dt: f32) void {
        self.tweenRes = MathHelper.clamp(self.tween.update(dt), 0.0, 1.0);
        if (self.debug == false) {
            self.transparency = @intFromFloat((self.tweenRes * 255));
        }
    }

    pub fn render(self: *TerrainView) !void {
        const a = if (self.animating) self.transparency else 255;
        const color: Color = .{ .r = 255, .g = 255, .b = 255, .a = a }; // TODO color or thickness different when isPad + DimmingLabel indicxating 2x or
        const line = RendererLine{
            .x1 = self.terrain.x1 + self.offsetX,
            .y1 = self.terrain.y1 + self.offsetY,
            .x2 = self.terrain.x1 + self.offsetX,
            .y2 = self.terrain.y1 + self.offsetY,
            .thickness = self.thickness,
            .color = color.toRl(),
            .rotation = self.transform.rotation,
        };
        const cmd = RendererCommand{ .zOrder = 0, .data = line };
        try self.rendererQueue.push(cmd);
    }
};

// displays terrain view according to data (isPad , positions )
