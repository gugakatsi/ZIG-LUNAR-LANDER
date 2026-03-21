// engine-context.zig
// Allocators, audio and renderer pointers/refs

const std = @import("std");
const window = @import("./window-wrapper.zig");
const audio = @import("./audio-renderer.zig");
const renderer = @import("./renderer/renderer.zig");
const rendererQueue = @import("./renderer/renderer-queue.zig");
const uiQueue = @import("./renderer/ui-event-queue.zig");
const guiRenderer = @import("./renderer/gui-renderer.zig");
const debugOpts = @import("./debug/debug-options.zig");
const sharedEvent = @import("./shared-event.zig");
const resManager = @import("./res-manager.zig");
const inputManager = @import("./input-manager.zig");

pub const Allocators = struct {
    gpa: std.mem.Allocator,
    level_arena: *std.heap.ArenaAllocator,
    frame_arena: *std.heap.ArenaAllocator,
};

pub const EngineContext = struct {
    allocators: Allocators = undefined,
    window: *window.WindowWrapper = undefined,
    renderer: *renderer.Renderer = undefined,
    rendererQueue: *rendererQueue.RendererQueue,
    uiQueue: *uiQueue.UiEventQueue,
    guiRenderer: *guiRenderer.InstantGuiRenderer,
    audio: *audio.AudioRenderer,
    sharedEvent: *sharedEvent.SharedEvent,
    resManager: *resManager.ResManager,
    inputManager: *inputManager.InputManager,
    debugOpts: debugOpts.DebugOptions = undefined,
};
