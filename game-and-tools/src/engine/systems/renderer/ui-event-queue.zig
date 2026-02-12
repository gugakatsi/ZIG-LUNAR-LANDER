const std = @import("std");
const renderer = @import("./renderer.zig");

pub const UiEvent = struct {
    id: i32,
};

pub const UiEventQueue = struct {
    allocator: std.mem.Allocator,
    queue: std.ArrayList(UiEvent),

    pub fn init(self: *UiEventQueue, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
        self.queue = std.ArrayList(UiEventQueue).init(allocator);
    }

    pub fn deinit(self: *UiEventQueue) void {
        self.queue.deinit();
    }

    pub fn push(self: *UiEventQueue, cmd: UiEvent) !void {
        try self.queue.append(cmd);
    }

    pub fn clear(self: *UiEventQueue) void {
        self.queue.clearRetainingCapacity();
    }
};
