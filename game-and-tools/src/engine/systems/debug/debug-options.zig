// debug-options.zig
// simple struct holding current debug opts for engine
pub const DebugOptions = struct {
    freezePhysics: bool = false,
    collisionOverlays: bool = false,
    renderOverlays: bool = false,
    renderCenterOverlays: bool = false,
    renderIdsOverlays: bool = false,
    frameByFrameLoop: bool = false,
    disableAudio: bool = false,
    disableFont: bool = false,
    disableImage: bool = false,
    disableInputs: bool = false,
    disableInputBuffering: bool = false,

    pub fn setAudioEnabled(self: *DebugOptions, enabled: bool) void {
        self.disableAudio = enabled;
    }

    pub fn setFreezePhysics(self: *DebugOptions, enabled: bool) void {
        self.freezePhysics = enabled;
    }

    pub fn setCollisionOverlays(self: *DebugOptions, enabled: bool) void {
        self.collisionOverlays = enabled;
    }

    pub fn setFrameByFrameLoop(self: *DebugOptions, enabled: bool) void {
        self.frameByFrameLoop = enabled;
    }
};

const std = @import("std");
const testing = std.testing;

test "DebugOptions default values" {
    const opts = DebugOptions{};

    try testing.expect(opts.freezePhysics == false);
    try testing.expect(opts.collisionOverlays == false);
    try testing.expect(opts.frameByFrameLoop == false);
}

test "setFreezePhysics toggles correctly" {
    var opts = DebugOptions{};

    opts.setFreezePhysics(true);
    try testing.expect(opts.freezePhysics == true);

    opts.setFreezePhysics(false);
    try testing.expect(opts.freezePhysics == false);
}

test "setCollisionOverlays toggles correctly" {
    var opts = DebugOptions{};

    opts.setCollisionOverlays(true);
    try testing.expect(opts.collisionOverlays == true);

    opts.setCollisionOverlays(false);
    try testing.expect(opts.collisionOverlays == false);
}

test "setFrameByFrameLoop toggles correctly" {
    var opts = DebugOptions{};

    opts.setFrameByFrameLoop(true);
    try testing.expect(opts.frameByFrameLoop == true);

    opts.setFrameByFrameLoop(false);
    try testing.expect(opts.frameByFrameLoop == false);
}

test "setters do not affect other flags" {
    var opts = DebugOptions{};

    opts.setFreezePhysics(true);
    try testing.expect(opts.freezePhysics == true);
    try testing.expect(opts.collisionOverlays == false);
    try testing.expect(opts.frameByFrameLoop == false);

    opts.setCollisionOverlays(true);
    try testing.expect(opts.freezePhysics == true);
    try testing.expect(opts.collisionOverlays == true);
    try testing.expect(opts.frameByFrameLoop == false);

    opts.setFrameByFrameLoop(true);
    try testing.expect(opts.freezePhysics == true);
    try testing.expect(opts.collisionOverlays == true);
    try testing.expect(opts.frameByFrameLoop == true);
}
