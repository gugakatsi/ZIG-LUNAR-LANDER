const std = @import("std");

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
};
