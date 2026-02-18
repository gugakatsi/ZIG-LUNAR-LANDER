// shared-event.zig
// simple array holding (fire-forget) events, ability to fire event then somewhere process it
const std = @import("std");

pub const SharedEventItem = struct {
    name: []const u8,
};

pub const SharedEvent = struct {
    allocator: std.mem.Allocator = undefined,
    currentEvents: std.ArrayList(SharedEventItem) = .empty,
    allEvents: std.ArrayList(SharedEventItem) = .empty,

    pub fn init(self: *SharedEvent, alloc: std.mem.Allocator) void {
        self.allocator = alloc;
    }

    pub fn deinit(self: *SharedEvent) void {
        self.currentEvents.deinit(self.allocator);
        self.allEvents.deinit(self.allocator);
    }

    pub fn fireEvent(self: *SharedEvent, name: []const u8) !void {
        const event = SharedEventItem{ .name = name };
        try self.currentEvents.append(self.allocator, event);
        try self.allEvents.append(self.allocator, event);
    }

    pub fn popEvent(self: *SharedEvent) ?SharedEventItem {
        if (self.currentEvents.items.len == 0)
            return null;

        return self.currentEvents.pop();
    }

    pub fn clearCurrentEvents(self: *SharedEvent) void {
        self.currentEvents.clearRetainingCapacity();
    }

    pub fn allEventsFromIndex(self: *SharedEvent, index: usize) []SharedEventItem {
        return self.allEvents.items[index..];
    }
};

test "fireEvent adds to both current and all events" {
    const gpa = std.testing.allocator;

    var shared = SharedEvent{};
    shared.init(gpa);
    defer shared.deinit();

    try shared.fireEvent("event1");

    try std.testing.expectEqual(@as(usize, 1), shared.currentEvents.items.len);
    try std.testing.expectEqual(@as(usize, 1), shared.allEvents.items.len);
    try std.testing.expectEqualStrings("event1", shared.currentEvents.items[0].name);
}

test "popEvent removes from currentEvents only" {
    const gpa = std.testing.allocator;

    var shared = SharedEvent{};
    shared.init(gpa);
    defer shared.deinit();

    try shared.fireEvent("event1");
    try shared.fireEvent("event2");

    const popped = shared.popEvent() orelse unreachable;

    try std.testing.expectEqualStrings("event2", popped.name);
    try std.testing.expectEqual(@as(usize, 1), shared.currentEvents.items.len);
    try std.testing.expectEqual(@as(usize, 2), shared.allEvents.items.len);
}

test "allEventsFromIndex returns correct slice" {
    const gpa = std.testing.allocator;

    var shared = SharedEvent{};
    shared.init(gpa);
    defer shared.deinit();

    try shared.fireEvent("a");
    try shared.fireEvent("b");
    try shared.fireEvent("c");

    const slice = shared.allEventsFromIndex(1);

    try std.testing.expectEqual(@as(usize, 2), slice.len);
    try std.testing.expectEqualStrings("b", slice[0].name);
    try std.testing.expectEqualStrings("c", slice[1].name);
}
