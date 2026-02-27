// map-view.zig
// scroll-view, takes player position and updates given terrain-view accordingly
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

const TerrainChunk = @import("./terrain-chunk.zig").TerrainChunk;

pub const OFFSET = enum { MIN, MAX, NONE };

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

pub const MapView = struct {
    rendererQueue: *RendererQueue,

    x: f32,
    y: f32,
    w: f32,
    h: f32,

    allocator: std.mem.Allocator,
    chunks: std.ArrayList(TerrainChunk),
    maxOffset: f32 = 0,
    minOffset: f32 = 0,

    animating: bool = false,

    pub fn init(self: *MapView, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
        self.chunks = .empty;

        self.minOffset = self.x - self.w;
        self.maxOffset = self.x + self.w * 2;

        self.chunks.append(allocator, TerrainChunk{
            .allocator = allocator,
            .x = self.x - self.w,
            .y = self.y,
            .h = self.h,
            .w = self.w,
            .padCount = 4,
        });
        self.chunks.append(allocator, TerrainChunk{
            .allocator = allocator,
            .x = self.x,
            .y = self.y,
            .h = self.h,
            .w = self.w,
            .padCount = 4,
        });
        self.chunks.append(allocator, TerrainChunk{
            .allocator = allocator,
            .x = self.x + self.w,
            .y = self.y,
            .h = self.h,
            .w = self.w,
            .padCount = 4,
        });
    }

    pub fn isChunkInViewPort(self: *MapView, chunk: *TerrainChunk, cameraX: f32) bool {
        const left = cameraX;
        const right = cameraX + self.w;

        const chunkLeft = chunk.x;
        const chunkRight = chunk.x + chunk.w;

        return chunkRight > left and chunkLeft < right;
    }

    pub fn needNewChunk(self: *MapView, cameraX: f32) OFFSET {
        if (cameraX + self.w > self.maxOffset) {
            return OFFSET.MAX;
        } else if (cameraX - self.w > self.minOffset) {
            return OFFSET.MIN;
        }
        return OFFSET.NONE;
    }

    pub fn markNotVisibleChunks(self: *MapView, x: f32) void {
        for (self.chunks.items) |*chunk| {
            if (self.isChunkInViewPort(chunk, x) == false) {
                chunk.visible = false;
            } else {
                chunk.visible = true;
            }
        }
    }

    pub fn addNewChunkIfNeeded(self: *MapView, x: f32) void {
        const offset = self.needNewChunk(x);
        if (offset == OFFSET.MAX) {
            self.chunks.append(self.allocator, TerrainChunk{
                .allocator = self.allocator,
                .x = self.maxOffset,
                .y = self.y,
                .h = self.h,
                .w = self.w,
                .padCount = 4,
            });
            self.maxOffset = self.maxOffset + self.w;
        } else if (offset == OFFSET.MIN) {
            self.chunks.append(self.allocator, TerrainChunk{
                .allocator = self.allocator,
                .x = self.minOffset - self.w,
                .y = self.y,
                .h = self.h,
                .w = self.w,
                .padCount = 4,
            });
            self.minOffset = self.minOffset - self.w;
        }
    }

    pub fn update(self: *MapView, x: f32, dt: f32) void {
        _ = dt;

        self.addNewChunkIfNeeded(x);
        self.markNotVisibleChunks(x);
    }

    pub fn render(self: *MapView) !void {
        // render all visible chunks
        for (self.chunks.items) |*chunk| {
            if (chunk.visible) {
                try chunk.render();
            }
        }
    }
};
