// engine-context.zig
// Allocators, audio and renderer pointers/refs

const std = @import("std");
const window = @import("./window-wrapper.zig");
const audio = @import("./audio-renderer.zig");
const renderer = @import("./renderer//renderer.zig");

pub const Allocators = struct {
    gpa: std.mem.Allocator,
    level_arena: std.heap.ArenaAllocator,
    frame_arena: std.heap.ArenaAllocator,
};

const EngineContext = struct {
    allocators: Allocators,
    window: window.WindowWrapper,
    renderer: renderer.Renderer,
    audio: audio.AudioRenderer,
    debugOpts: usize,
    // current game state

    pub fn init(self: *EngineContext) void {}
};
