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
    allocator: std.mem.Allocator = undefined,
    queue: std.ArrayList(RenderCommand) = .empty,

    pub fn init(self: *RendererQueue, allocator: std.mem.Allocator) void {
        self.queue = .empty;
        self.allocator = allocator;
    }

    pub fn deinit(self: *RendererQueue) void {
        self.queue.deinit(self.allocator);
    }

    pub fn push(self: *RendererQueue, cmd: RenderCommand) !void {
        try self.queue.append(self.allocator, cmd);
    }

    pub fn pop(self: *RendererQueue) ?RenderCommand {
        if (self.queue.items.len == 0)
            return null;

        return self.queue.pop();
    }

    pub fn clear(self: *RendererQueue) void {
        self.queue.clearRetainingCapacity();
    }
};

// const testing = std.testing;

// test "push adds render command" {
//     var rq = RendererQueue{};
//     rq.init(testing.allocator);
//     defer rq.deinit();

//     const dummy_data = std.mem.zeroes(renderer.RendererData);

//     const cmd = RenderCommand{
//         .zOrder = 5,
//         .data = dummy_data,
//     };

//     try rq.push(cmd);

//     try testing.expectEqual(@as(usize, 1), rq.queue.items.len);
//     try testing.expectEqual(@as(i16, 5), rq.queue.items[0].zOrder);
// }

// test "pop returns last pushed command (LIFO)" {
//     var rq = RendererQueue{};
//     rq.init(testing.allocator);
//     defer rq.deinit();

//     const dummy = std.mem.zeroes(renderer.RendererData);

//     try rq.push(.{ .zOrder = 1, .data = dummy });
//     try rq.push(.{ .zOrder = 2, .data = dummy });

//     const popped = rq.pop() orelse unreachable;

//     try testing.expectEqual(@as(i16, 2), popped.zOrder);
//     try testing.expectEqual(@as(usize, 1), rq.queue.items.len);
// }

// test "pop returns null when empty" {
//     var rq = RendererQueue{};
//     rq.init(testing.allocator);
//     defer rq.deinit();

//     const popped = rq.pop();

//     try testing.expect(popped == null);
// }

// test "clear removes all items but keeps capacity" {
//     var rq = RendererQueue{};
//     rq.init(testing.allocator);
//     defer rq.deinit();

//     const dummy = std.mem.zeroes(renderer.RendererData);

//     try rq.push(.{ .zOrder = 10, .data = dummy });
//     try rq.push(.{ .zOrder = 20, .data = dummy });

//     const capacity_before = rq.queue.capacity;

//     rq.clear();

//     try testing.expectEqual(@as(usize, 0), rq.queue.items.len);
//     try testing.expectEqual(capacity_before, rq.queue.capacity);
// }
