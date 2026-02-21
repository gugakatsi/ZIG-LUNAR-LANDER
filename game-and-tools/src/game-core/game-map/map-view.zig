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

pub const AREAS = enum {
    SAFE,
    LEFT_EDGE,
    RIGHT_EDGE,
};

pub const MapView = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,

    allocator: std.mem.Allocator,
    chunks: std.ArrayList(TerrainChunk),

    animating: bool = false,

    pub fn init(self: *MapView, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
        self.chunks = .empty;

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

    pub fn isChunkInViewPort(self: *MapView, chunk: *TerrainChunk) bool {
        if ((chunk.x >= (self.x - 50)) or ((chunk.x + chunk.w) < (self.x + self.w))) {
            return true;
        }
        return false;
    }

    pub fn trackViewPort(self: *MapView, x: f32) bool {
        _ = self;
        _ = x;
    }

    pub fn getObjectMapIndex(self: *MapView, x: f32) usize {
        // if () {

        // }
        _ = self;
        _ = x;
        return 0;
    }

    pub fn getObjectMapArea(self: *MapView, x: f32) AREAS {}

    pub fn update(self: *MapView, x: f32, dir: i8, dt: f32) void {
        _ = dt;
        const objectEdge = self.getObjectMapArea(x);
        if (objectEdge == AREAS.LEFT_EDGE) {} else if (objectEdge == AREAS.RIGHT_EDGE) {}

        // 1. Check if player is on one of the edges
        // 2. if yes update positions
        // 3. iterate see if current visible chunks any of them are out of range -> if yes mark as not render
    }

    pub fn render() []RendererData {
        // render all visible chunks
    }
};
