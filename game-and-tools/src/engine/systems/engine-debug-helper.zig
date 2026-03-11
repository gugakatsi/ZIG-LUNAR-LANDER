const std = @import("std");

const rl = @import("raylib");

const inputManager = @import("./input-manager.zig");
const inputHelper = inputManager.RayKey;

const RendererQueue = @import("./renderer/renderer-queue.zig").RendererQueue;
const UiQueue = @import("./renderer/ui-event-queue.zig").UiEventQueue;

const EngineCtx = @import("./engine-context.zig").EngineContext;
const DebugOpts = @import("./debug/debug-options.zig").DebugOptions;

pub const EngineDebugData = struct {
    rendererQueueSize: usize,
    uiQueueSize: usize,
    renderIdsEnabled: bool,
    renderOverlaysEnabled: bool,
    renderCentersEnabled: bool,
};

pub const EngineDebugHelper = struct {
    inputManager: *inputManager.InputManager,

    data: EngineDebugData = EngineDebugData{
        .rendererQueueSize = 0,
        .uiQueueSize = 0,
        .renderIdsEnabled = false,
        .renderCentersEnabled = false,
        .renderOverlaysEnabled = false,
    },
    debugOpts: *DebugOpts,
    engineCtx: *EngineCtx,

    pub fn calcData(self: *EngineDebugHelper) void {
        self.data.rendererQueueSize = self.getCurrentRenderQueueSize();
        self.data.uiQueueSize = self.getCurrentUiQueueSize();
    }

    pub fn getCurrentRenderQueueSize(self: *EngineDebugHelper) !usize {
        return self.engineCtx.rendererQueue.queue.items.len;
    }

    pub fn getCurrentUiQueueSize(self: *EngineDebugHelper) !usize {
        return self.engineCtx.rendererQueue.queue.items.len;
    }

    pub fn printHelpInConsole(self: *EngineDebugHelper) void {
        _ = self;
        std.debug.print("PRESS 1 for RENDER_OVERLAY \n PRESS 2 for COLL_OVERLAY \n", .{});
    }

    pub fn registerDebugHotKeys(self: *EngineDebugHelper) void {
        // render overlays
        if (self.inputManager.isKeyPressed(rl.KeyboardKey.kp_1)) {
            self.debugOpts.renderOverlays = !self.debugOpts.renderOverlays;
        }
        // collision overlays
        if (self.inputManager.isKeyPressed(rl.KeyboardKey.kp_2)) {
            self.debugOpts.collisionOverlays = !self.debugOpts.collisionOverlays;
        }
    }
};
