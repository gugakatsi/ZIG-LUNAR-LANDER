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
    rendererQueue: *RendererQueue,
    allocator: std.mem.Allocator,

    visible: bool = true,

    lastChunkY: ?i32 = undefined,
    firstChunkY: ?i32 = undefined,
    reverse: bool = false,

    x: i32,
    y: i32,
    w: i32,
    h: i32,
    color: Color,

    segWidth: i32 = 25,
    padCount: usize,

    offsetX: i32 = 0,
    offsetY: i32 = 0,

    chunk: std.ArrayList(Terrain) = .empty,

    // initialize single chunk or should it?
    pub fn init(self: *TerrainChunk, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        self.chunk = try TerrainGenerator.generateTerrain(self.allocator, self.w, self.segWidth, self.h, self.padCount, self.lastChunkY, self.firstChunkY);
        TerrainGenerator.applyOffsets(&self.chunk, self.x, self.y);
    }

    pub fn deinit(self: *TerrainChunk) void {
        self.chunk.deinit(self.allocator);
    }

    // move whole chunk by offset
    pub fn move(self: *TerrainChunk, offsetX: i32, offsetY: i32) void {
        self.offsetX = self.offsetX + offsetX;
        self.offsetY = self.offsetY + offsetY;
    }

    pub fn getLastTerrainY(self: *TerrainChunk) i32 {
        if (self.chunk.items.len == 0) return 0;
        return self.chunk.items[self.chunk.items.len - 1].y2;
    }

    pub fn getFirstTerrainY(self: *TerrainChunk) i32 {
        if (self.chunk.items.len == 0) return 0;
        return self.chunk.items[0].y1;
    }

    // render IGNORE TYPE ISSUES JSUT FOR CONECPT
    pub fn render(self: *TerrainChunk) !void {
        if (self.reverse) {
            for (self.chunk.items, 0..) |_, i| {
                const idx = self.chunk.items.len - 1 - i; // reverse index
                const item = &self.chunk.items[idx];

                const animating = if (item.isPad) true else false;
                var trrn = TerrainView{
                    .rendererQueue = self.rendererQueue,
                    .terrain = item.*,
                    .color = self.color,
                    .offsetX = self.offsetX,
                    .offsetY = self.offsetY,
                    .animating = animating,
                };
                try trrn.render();
            }
        } else {
            for (self.chunk.items) |*item| {
                const animating = if (item.isPad) true else false;
                var trrn = TerrainView{ .rendererQueue = self.rendererQueue, .terrain = item.*, .color = self.color, .offsetX = self.offsetX, .offsetY = self.offsetY, .animating = animating };
                try trrn.render();
            }
        }
    }
};
