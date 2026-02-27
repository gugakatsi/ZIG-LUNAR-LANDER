// Terrain-chunk.zig
// Couple of Terrain struct, in sorted order
// Draw according to x, y whole chunk
const std = @import("std");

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

const EngineContext = @import("engine").engineContext.EngineContext;

const Terrain = @import("./terrain-generator.zig").Terrain;
const TerrainView = @import("./terrain-view.zig").TerrainView;
const TerrainGenerator = @import("./terrain-generator.zig");

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

pub const TerrainChunk = struct {
    allocator: std.mem.Allocator,

    visible: bool = true,

    x: f32,
    y: f32,
    w: f32,
    h: f32,
    color: Color,

    segWidth: f32,
    padCount: usize,

    offsetX: f32 = 0.0,
    offsetY: f32 = 0.0,

    chunk: std.ArrayList(Terrain),

    // initialize single chunk or should it?
    pub fn init(self: *TerrainChunk, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        self.chunk = try TerrainGenerator.generateTerrain(self.allocator, self.w, self.segWidth, self.h, self.padCount);
    }

    pub fn deinit(self: *TerrainChunk) void {
        self.chunk.deinit(self.allocator);
    }

    // move whole chunk by offset
    pub fn move(self: *TerrainChunk, offsetX: f32, offsetY: f32) void {
        self.offsetX = self.offsetX + offsetX;
        self.offsetY = self.offsetY + offsetY;
    }

    // render IGNORE TYPE ISSUES JSUT FOR CONECPT
    pub fn render(self: *TerrainChunk) !void {
        for (self.chunk.items) |item| {
            const trrn = TerrainView{ .terrain = item, .color = self.color, .offsetX = self.offsetX, .offsetY = self.offsetY };
            try trrn.render();
        }
    }
};
