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

// TODO: split left and right wings in 2 chunks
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
    rightChunks: std.ArrayList(TerrainChunk) = .empty,
    leftChunks: std.ArrayList(TerrainChunk) = .empty,
    maxOffset: i32 = 0,
    minOffset: i32 = 0,

    animating: bool = false,

    pub fn init(self: *MapView, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        self.rightChunks = .empty;
        self.leftChunks = .empty;

        self.minOffset = self.x - self.w;
        self.maxOffset = self.x + self.w * 2;

        try self.leftChunks.append(allocator, TerrainChunk{
            .rendererQueue = self.rendererQueue,
            .color = self.terrainColor,
            .allocator = allocator,
            .x = self.x - self.w,
            .y = self.y,
            .h = self.h,
            .w = self.w,
            .padCount = 4,
        });
        try self.initChunk(&self.leftChunks, 0);
        try self.leftChunks.append(allocator, TerrainChunk{
            .rendererQueue = self.rendererQueue,
            .color = self.terrainColor,
            .allocator = allocator,
            .lastChunkY = self.leftChunks.items[0].getLastTerrainY() - self.y,
            .x = self.x,
            .y = self.y,
            .h = self.h,
            .w = self.w,
            .padCount = 4,
        });
        try self.initChunk(&self.leftChunks, 1);
        try self.rightChunks.append(allocator, TerrainChunk{
            .rendererQueue = self.rendererQueue,
            .color = self.terrainColor,
            .allocator = allocator,
            .lastChunkY = self.leftChunks.items[1].getLastTerrainY() - self.y,
            .x = self.x + self.w,
            .y = self.y,
            .h = self.h,
            .w = self.w,
            .padCount = 4,
        });
        try self.initChunk(&self.rightChunks, 0);
        // std.debug.print("TERRAIN 1 DATA {any}", .{self.chunks.items[1].getLastTerrainY()});
    }

    // pub fn initChunks(self: *MapView, chunks: []TerrainChunk) !void {
    //     for (chunks) |*chunk| {
    //         try chunk.init(self.allocator);
    //     }
    // }

    pub fn initChunk(self: *MapView, chunks: *std.ArrayList(TerrainChunk), index: usize) !void {
        try chunks.items[index].init(self.allocator);
    }

    pub fn deinit(self: *MapView) void {
        for (self.rightChunks.items) |*chunk| {
            chunk.deinit();
        }
        for (self.leftChunks.items) |*chunk| {
            chunk.deinit();
        }
        self.rightChunks.deinit(self.allocator);
        self.leftChunks.deinit(self.allocator);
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
        } else if (cameraX - self.w < self.minOffset) {
            return OFFSET.MIN;
        }
        return OFFSET.NONE;
    }

    pub fn markNotVisibleChunks(self: *MapView, x: i32) void {
        for (self.leftChunks.items) |*chunk| {
            if (self.isChunkInViewPort(chunk, x) == false) {
                chunk.visible = false;
            } else {
                chunk.visible = true;
            }
        }
        for (self.rightChunks.items) |*chunk| {
            if (self.isChunkInViewPort(chunk, x) == false) {
                chunk.visible = false;
            } else {
                chunk.visible = true;
            }
        }
    }

    pub fn addNewChunkIfNeeded(self: *MapView, x: i32) !void {
        const offset = self.needNewChunk(x);

        if (offset == OFFSET.MAX) {
            const lastY = self.rightChunks.items[self.rightChunks.items.len - 1].getLastTerrainY() - self.y;
            try self.rightChunks.append(self.allocator, TerrainChunk{
                .color = self.terrainColor,
                .rendererQueue = self.rendererQueue,
                .allocator = self.allocator,
                .lastChunkY = lastY,
                .x = self.maxOffset,
                .y = self.y,
                .h = self.h,
                .w = self.w,
                .padCount = 4,
            });
            try self.initChunk(&self.rightChunks, self.rightChunks.items.len - 1);
            self.maxOffset += self.w;
        } else if (offset == OFFSET.MIN) {
            // find the left-most chun
            // FIXME techincal
            const firstChunkY = if (self.leftChunks.items.len == 2) self.leftChunks.items[0].getFirstTerrainY() - self.y else self.leftChunks.items[self.leftChunks.items.len - 1].getFirstTerrainY() - self.y;
            try self.leftChunks.append(self.allocator, TerrainChunk{
                .reverse = false,
                .color = self.terrainColor,
                .rendererQueue = self.rendererQueue,
                .allocator = self.allocator,
                .lastChunkY = undefined,
                .firstChunkY = firstChunkY,
                .x = self.minOffset - self.w,
                .y = self.y,
                .h = self.h,
                .w = self.w,
                .padCount = 4,
            });
            try self.initChunk(&self.leftChunks, self.leftChunks.items.len - 1);
            self.minOffset -= self.w;
        }
    }

    pub fn update(self: *MapView, x: i32, dt: f32) !void {
        _ = dt;
        try self.addNewChunkIfNeeded(x);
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
        for (self.rightChunks.items) |*chunk| {
            if (chunk.visible) {
                try chunk.render();
            }
        }
        // Left
        for (self.leftChunks.items) |*chunk| {
            if (chunk.visible) {
                try chunk.render();
            }
        }
    }
};
