// map-view.zig
// scroll-view, takes player position and updates given terrain-view accordingly
const std = @import("std");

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

const TerrainChunk = @import("./terrain-chunk.zig").TerrainChunk;

pub const MapView = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,

    chunks: []u8,

    animating: bool = false,

    pub fn setChunks(chunks: []u8) void {}

    pub fn init(x: f32, y: f32, w: f32, h: f32) void {}

    pub fn update(x: f32, y: f32, dt: f32) void {}

    pub fn render() []RendererData {}
};

// 1. take terrain generator data as input , updateable
// 2. spread in 3 chunks (or X chunks)
// 3. update positions of chunks ( display ) accrdng to given object's x (player)
// 4. Imperative api for settings/adding chunks
