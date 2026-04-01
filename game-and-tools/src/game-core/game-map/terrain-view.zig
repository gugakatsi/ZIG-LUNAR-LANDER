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

const DimmingLabel = @import("game-core").DimmingLabel;

const CHelper = renderer.cHelpers.CHelpers;

const EngineContext = @import("engine").engineContext.EngineContext;

pub const TerrainView = struct {
    rendererQueue: *RendererQueue,

    terrain: terrainGenerator.Terrain,
    rotation: i32 = 0,
    w: i32 = 0,
    h: i32 = 0,
    thickness: i32 = 1,
    color: Color,
    padColor: Color = Color{
        .r = 0,
        .g = 255,
        .b = 0,
        .a = 25,
    },

    offsetX: i32 = 0,
    offsetY: i32 = 0,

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

    bonusLabel: ?renderer.renderer.RendererText = null,
    bonusTitle: [:0]const u8 = undefined,
    bonusBuffer: [64:0]u8 = undefined,

    pub fn init() void {}

    pub fn update(self: *TerrainView, dt: f32) void {
        self.tweenRes = MathHelper.clamp(self.tween.update(dt), 0.0, 1.0);
        if (self.debug == false) {
            self.transparency = @intFromFloat((self.tweenRes * 255));
        }
    }

    pub fn render(self: *TerrainView) !void {
        const a = if (self.animating) self.transparency else 255;
        var color = if (self.terrain.isPad) self.padColor else self.color;
        color.a = a;
        const line = RendererLine{
            .x1 = self.terrain.x1 + self.offsetX,
            .y1 = self.terrain.y1 + self.offsetY,
            .x2 = self.terrain.x2 + self.offsetX,
            .y2 = self.terrain.y2 + self.offsetY,
            .thickness = self.thickness,
            .color = color.toRl(),
            .rotation = self.rotation,
        };
        const cmd = RendererCommand{ .zOrder = 0, .data = RendererData{
            .line = line,
        } };
        try self.rendererQueue.push(cmd);

        // Bonus title
        // if (!self.terrain.isPad) return;
        if (self.bonusLabel) |label| {
            const cmd1 = RendererCommand{ .zOrder = 0, .data = RendererData{
                .text = label,
            } };
            try self.rendererQueue.push(cmd1);
        } else {
            self.bonusTitle = try CHelper.toCStackString(&self.bonusBuffer, "X2");
            self.bonusLabel = RendererText{
                .color = color.toRl(),
                .x = self.terrain.x1 + 4,
                .y = self.terrain.y1 + 50,
                .fontSize = 20,
                .rotation = 0,
                .text = self.bonusTitle,
            };
            if (self.bonusLabel) |label| {
                const cmd1 = RendererCommand{ .zOrder = 0, .data = RendererData{
                    .text = label,
                } };
                try self.rendererQueue.push(cmd1);
            }
        }
    }
};

// displays terrain view according to data (isPad , positions )
