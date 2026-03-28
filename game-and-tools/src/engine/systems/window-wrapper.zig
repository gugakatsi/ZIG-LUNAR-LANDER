// window-wrapper.zig
// raylib window api wrapper for simplicity and some simplified funcs
const rl = @import("raylib");

pub const ScreenConfig = struct {
    w: i32,
    h: i32,
    title: []const u8,
    targetFps: i32 = 60,
};

pub const WindowWrapper = struct {
    config: ScreenConfig = undefined,

    pub fn initWindow(self: *WindowWrapper, config: ScreenConfig) void {
        self.config = config;
        rl.initWindow(config.w, config.h, ""); // config.title
        rl.setTargetFPS(config.targetFps);
        // rl.toggleFullscreen();
    }

    pub fn windowShouldClose() bool {
        return rl.windowShouldClose();
    }

    pub fn getFullScreenW() i32 {
        return rl.getMonitorWidth(0);
    }

    pub fn getFullScreenH() i32 {
        return rl.getMonitorHeight(0);
    }

    pub fn setTargetFps(self: *WindowWrapper, fps: i32) void {
        _ = self;
        rl.setTargetFPS(fps);
    }

    pub fn getFps(self: *WindowWrapper) i32 {
        _ = self;
        return rl.getFPS();
    }

    pub fn getFrameTime(self: *WindowWrapper) f32 {
        _ = self;
        return rl.getFrameTime();
    }

    pub fn getTime(self: *WindowWrapper) f64 {
        _ = self;
        return rl.getTime();
    }

    pub fn isMinimized() bool {
        return rl.isWindowState(rl.ConfigFlags{ .window_minimized = true });
    }

    pub fn isUnFocused() bool {
        return rl.isWindowState(rl.ConfigFlags{ .window_unfocused = true });
    }

    pub fn close() void {
        rl.closeWindow();
    }
};
