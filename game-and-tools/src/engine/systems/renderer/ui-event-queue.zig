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
    allocator: std.mem.Allocator = undefined,
    queue: std.ArrayList(UiEvent) = .empty,

    pub fn init(self: *UiEventQueue, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
    }

    pub fn deinit(self: *UiEventQueue) void {
        self.queue.deinit(self.allocator);
    }

    pub fn push(self: *UiEventQueue, cmd: UiEvent) !void {
        try self.queue.append(self.allocator, cmd);
    }

    pub fn pop(self: *UiEventQueue) ?UiEvent {
        if (self.queue.items.len == 0)
            return null;

        return self.queue.pop();
    }

    pub fn clear(self: *UiEventQueue) void {
        self.queue.clearRetainingCapacity();
    }
};

const testing = std.testing;

test "push adds event to queue" {
    var queue = UiEventQueue{};
    queue.init(testing.allocator);
    defer queue.deinit();

    const event = UiEvent{
        .id = 1,
        .event_type = .button_clicked,
    };

    try queue.push(event);

    try testing.expectEqual(@as(usize, 1), queue.queue.items.len);
    try testing.expectEqual(@as(i32, 1), queue.queue.items[0].id);
}

test "pop returns last pushed event (LIFO behavior)" {
    var queue = UiEventQueue{};
    queue.init(testing.allocator);
    defer queue.deinit();

    try queue.push(.{ .id = 1, .event_type = .button_clicked });
    try queue.push(.{ .id = 2, .event_type = .slider_changed });

    const popped = queue.pop() orelse unreachable;

    try testing.expectEqual(@as(i32, 2), popped.id);
    try testing.expectEqual(UiEventType.slider_changed, popped.event_type);
    try testing.expectEqual(@as(usize, 1), queue.queue.items.len);
}

test "pop returns null when empty" {
    var queue = UiEventQueue{};
    queue.init(testing.allocator);
    defer queue.deinit();

    const popped = queue.pop();

    try testing.expect(popped == null);
}

test "clear removes all items but keeps capacity" {
    var queue = UiEventQueue{};
    queue.init(testing.allocator);
    defer queue.deinit();

    try queue.push(.{ .id = 1, .event_type = .button_clicked });
    try queue.push(.{ .id = 2, .event_type = .slider_changed });

    const capacity_before = queue.queue.capacity;

    queue.clear();

    try testing.expectEqual(@as(usize, 0), queue.queue.items.len);
    try testing.expectEqual(capacity_before, queue.queue.capacity);
}
