// replay-loop.zig
// saves and replays some part of any gameloop scene, do not know how yet!
const std = @import("std");

pub const ReplayMode = enum {
    RECORDING,
    REPLAYING,
};

pub const SceneFrame = struct {
    // Ship
    shipX: f32,
    shipY: f32,
    shipRotation: f32,
    // Engine
    shipVX: f32,
    shipVY: f32,
    maxHSpeed: f32 = 200.0,
    maxVSpeed: f32 = 200.0,
    currentVSpeed: f32 = 0,
    currentHSpeed: f32 = 0,
    currentRotationAngle: f32 = 0,
    altitude: f32 = 0,
    rotationSpeed: f32 = 120,
    maxRotation: f32 = 90,
    thrustPower: f32 = 300,
    thrustAnimValue: f32 = 0.0,
};

pub const SceneFrameRingBuffer = struct {
    allocator: std.mem.Allocator = undefined,
    buffer: std.ArrayList(SceneFrame) = .empty,

    maxSize: i32 = 400, // Frames
    index: usize = 0,

    pub fn init(self: *SceneFrameRingBuffer) void {
        self.buffer = .empty;
    }

    pub fn deinit(self: *SceneFrameRingBuffer) void {
        self.buffer.deinit(self.allocator);
    }

    pub fn addFrame(self: *SceneFrameRingBuffer, frame: SceneFrame) !void {
        if (self.buffer.items.len < self.maxSize) {
            try self.buffer.append(self.allocator, frame);
        } else {
            self.buffer.items[self.index] = frame;
        }

        self.index = (self.index + 1) % @as(usize, @intCast(self.maxSize));
    }

    pub fn isFull(self: *const SceneFrameRingBuffer) bool {
        return self.buffer.items.len == @as(usize, @intCast(self.maxSize));
    }

    // Oldest -> newest
    pub fn getChronological(self: *const SceneFrameRingBuffer, logical_index: usize) usize {
        if (!self.isFull()) {
            return logical_index;
        }

        const start = self.index; // oldest item when full
        const physical_index = (start + logical_index) % @as(usize, @intCast(self.maxSize));
        return physical_index;
    }
};

// Render ship only
pub const ReplayLoop = struct {
    mode: ReplayMode,

    pub fn init() void {}

    pub fn update(dt: f32) void {
        _ = dt;
    }

    pub fn render() void {}
};

const testing = std.testing;

fn makeFrame(x: f32) SceneFrame {
    return SceneFrame{
        .shipX = x,
        .shipY = 0,
        .shipRotation = 0,
        .shipVX = 0,
        .shipVY = 0,
    };
}

test "ring buffer appends frames until capacity" {
    var rb = SceneFrameRingBuffer{
        .allocator = testing.allocator,
        .maxSize = 3,
    };
    rb.init();
    defer rb.deinit();

    try rb.addFrame(makeFrame(1));
    try rb.addFrame(makeFrame(2));
    try rb.addFrame(makeFrame(3));

    try testing.expectEqual(@as(usize, 3), rb.buffer.items.len);
    try testing.expectEqual(@as(f32, 1), rb.buffer.items[0].shipX);
    try testing.expectEqual(@as(f32, 2), rb.buffer.items[1].shipX);
    try testing.expectEqual(@as(f32, 3), rb.buffer.items[2].shipX);
}

test "ring buffer overwrites oldest frame when full" {
    var rb = SceneFrameRingBuffer{
        .allocator = testing.allocator,
        .maxSize = 3,
    };
    rb.init();
    defer rb.deinit();

    try rb.addFrame(makeFrame(1));
    try rb.addFrame(makeFrame(2));
    try rb.addFrame(makeFrame(3));
    try rb.addFrame(makeFrame(4)); // overwrite index 0

    try testing.expectEqual(@as(usize, 3), rb.buffer.items.len);

    try testing.expectEqual(@as(f32, 4), rb.buffer.items[0].shipX);
    try testing.expectEqual(@as(f32, 2), rb.buffer.items[1].shipX);
    try testing.expectEqual(@as(f32, 3), rb.buffer.items[2].shipX);
}

test "ring buffer index wraps correctly" {
    var rb = SceneFrameRingBuffer{
        .allocator = testing.allocator,
        .maxSize = 3,
    };
    rb.init();
    defer rb.deinit();

    try rb.addFrame(makeFrame(1));
    try rb.addFrame(makeFrame(2));
    try rb.addFrame(makeFrame(3));
    try rb.addFrame(makeFrame(4));
    try rb.addFrame(makeFrame(5));

    try testing.expectEqual(@as(usize, 2), rb.index);
}

test "buffer length never exceeds maxSize" {
    var rb = SceneFrameRingBuffer{
        .allocator = testing.allocator,
        .maxSize = 3,
    };
    rb.init();
    defer rb.deinit();

    var i: usize = 0;
    while (i < 10) : (i += 1) {
        try rb.addFrame(makeFrame(@floatFromInt(i)));
    }

    try testing.expectEqual(@as(usize, 3), rb.buffer.items.len);
}
