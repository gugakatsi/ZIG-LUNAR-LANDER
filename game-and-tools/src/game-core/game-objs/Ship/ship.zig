// ship.zig
// ship object, exposes ship struct, binds ship-engine, renders related structures of ship (gives render stuff) overall binds ship struct
const renderer = @import("engine");
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererLine = renderer.renderer.RendererLine;

const MathHelper = renderer.math.MathHelper;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const EngineContext = @import("engine").engineContext.EngineContext;

pub const Ship = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    colliderObject: struct {}, // from engine
    shipEngine: struct {},

    displayData: struct {}, // cosmetic, Body, legs, mill for thrust

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render(dt: f32) []RenderData {}
};
