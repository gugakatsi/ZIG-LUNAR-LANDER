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

    x: i32,
    y: i32,
    w: i32,
    h: i32,

    terrainColor: Color = Color{
        .a = 255,
        .b = 255,
        .g = 255,
        .r = 255,
    },

    allocator: std.mem.Allocator = undefined,
    chunks: std.ArrayList(TerrainChunk) = .empty,
    maxOffset: i32 = 0,
    minOffset: i32 = 0,

    animating: bool = false,

    pub fn init(self: *MapView, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        self.chunks = .empty;

        self.minOffset = self.x - self.w;
        self.maxOffset = self.x + self.w * 2;

        // try self.chunks.append(allocator, TerrainChunk{
        //     .rendererQueue = self.rendererQueue,
        //     .color = self.terrainColor,
        //     .allocator = allocator,
        //     .x = self.x - self.w,
        //     .y = self.y,
        //     .h = self.h,
        //     .w = self.w,
        //     .padCount = 4,
        // });
        try self.chunks.append(allocator, TerrainChunk{
            .rendererQueue = self.rendererQueue,
            .color = self.terrainColor,
            .allocator = allocator,
            .x = self.x,
            .y = self.y,
            .h = self.h,
            .w = self.w,
            .padCount = 4,
        });
        // try self.chunks.append(allocator, TerrainChunk{
        //     .rendererQueue = self.rendererQueue,
        //     .color = self.terrainColor,
        //     .allocator = allocator,
        //     .x = self.x + self.w,
        //     .y = self.y,
        //     .h = self.h,
        //     .w = self.w,
        //     .padCount = 4,
        // });

        try self.initChunks(self.chunks.items);
        std.debug.print("TERRAIN 1 DATA {any}", .{self.chunks.items[0].chunk.items});
    }

    pub fn initChunks(self: *MapView, chunks: []TerrainChunk) !void {
        for (chunks) |*chunk| {
            try chunk.init(self.allocator);
        }
    }

    pub fn deinit(self: *MapView) void {
        self.chunks.deinit();
    }

    pub fn isChunkInViewPort(self: *MapView, chunk: *TerrainChunk, cameraX: i32) bool {
        const left = cameraX;
        const right = cameraX + self.w;

        const chunkLeft = chunk.x;
        const chunkRight = chunk.x + chunk.w;

        return chunkRight > left and chunkLeft < right;
    }

    pub fn needNewChunk(self: *MapView, cameraX: i32) OFFSET {
        if (cameraX + self.w > self.maxOffset) {
            return OFFSET.MAX;
        } else if (cameraX - self.w > self.minOffset) {
            return OFFSET.MIN;
        }
        return OFFSET.NONE;
    }

    pub fn markNotVisibleChunks(self: *MapView, x: i32) void {
        for (self.chunks.items) |*chunk| {
            if (self.isChunkInViewPort(chunk, x) == false) {
                chunk.visible = false;
            } else {
                chunk.visible = true;
            }
        }
    }

    pub fn addNewChunkIfNeeded(self: *MapView, x: i32) void {
        const offset = self.needNewChunk(x);
        if (offset == OFFSET.MAX) {
            self.chunks.append(self.allocator, TerrainChunk{
                .color = self.terrainColor,
                .renderingQueue = self.rendererQueue,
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
                .color = self.terrainColor,
                .renderingQueue = self.rendererQueue,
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

    pub fn update(self: *MapView, x: i32, dt: f32) void {
        _ = dt;
        self.addNewChunkIfNeeded(x);
        self.markNotVisibleChunks(x);

        // // update
        // for (self.chunks.items) |*chunk| {
        //     if (chunk.visible) {
        //         try chunk.update(dt);
        //     }
        // }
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
