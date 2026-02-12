// Queue
// Z-order
// RenderLayers?
// CameraAware?
// FrameStatistics?
//
const std = @import("std");
const renderer = @import("./renderer.zig");

pub const RenderCommand = struct {
    zOrder: i16 = 0,
    data: renderer.RendererData,
};

pub const RendererQueue = struct {
    allocator: std.mem.Allocator,
    queue: std.ArrayList(RenderCommand),

    pub fn init(self: *RendererQueue, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
        self.queue = std.ArrayList(RenderCommand).init(allocator);
    }

    pub fn deinit(self: *RendererQueue) void {
        self.queue.deinit();
    }

    pub fn push(self: *RendererQueue, cmd: RenderCommand) !void {
        try self.queue.append(cmd);
    }

    pub fn clear(self: *RendererQueue) void {
        self.queue.clearRetainingCapacity();
    }
};
