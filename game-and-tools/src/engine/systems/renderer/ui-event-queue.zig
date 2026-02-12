const std = @import("std");
const renderer = @import("./renderer.zig");

pub const UiEventType = enum {
    button_clicked,
    slider_changed,
    input_changed,
};

pub const UiEvent = struct {
    id: i32,
    event_type: UiEventType,
};

pub const UiEventQueue = struct {
    allocator: std.mem.Allocator,
    queue: std.ArrayList(UiEvent),

    pub fn init(self: *UiEventQueue, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
        self.queue = std.ArrayList(UiEvent).init(allocator);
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
