// debug-log.zig
const std = @import("std");

pub const DebugLogLevel = enum {
    WARNING,
    INFO,
    ERROR,
};

pub const DebugLog = struct {
    pub fn logEngine(comptime fmt: []const u8, args: anytype, level: DebugLogLevel) void {
        switch (level) {
            .WARNING => std.debug.print("[WARNING] " ++ fmt, args),
            .INFO => std.debug.print("[INFO] " ++ fmt, args),
            .ERROR => std.debug.print("[ERROR] " ++ fmt, args),
        }
    }

    pub fn logEngineError(comptime fmt: []const u8, args: anytype) void {
        DebugLog.logEngine(fmt, args, DebugLogLevel.ERROR);
    }

    pub fn logEngineWarning(comptime fmt: []const u8, args: anytype) void {
        DebugLog.logEngine(fmt, args, DebugLogLevel.WARNING);
    }

    pub fn logEngineInfo(comptime fmt: []const u8, args: anytype) void {
        DebugLog.logEngine(fmt, args, DebugLogLevel.INFO);
    }
};
