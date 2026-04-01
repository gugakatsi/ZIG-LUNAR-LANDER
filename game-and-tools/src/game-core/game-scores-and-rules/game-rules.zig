// game-rules.zig
// set of game-rules checkers fn-s, with descr as comments
const engine = @import("engine");
const EngineCtx = engine.engineContext.EngineContext;

pub const LANDING_TYPES = enum {
    PERFECT,
    OKAY,
    COMM_DISABLED,
    MAROONED,
    CRASH,
};

pub const CRASH_TYPES = enum { FATAL };

pub fn landingRuleToString(t: LANDING_TYPES) []const u8 {
    return switch (t) {
        .PERFECT => "LE_PERFECT",
        .OKAY => "LE_OKAY",
        .COMM_DISABLED => "LE_COMM_DISABLED",
        .MAROONED => "LE_MAROONED",
        .CRASH => "LE_CRASHED",
    };
}

pub fn crashRuleToString(t: CRASH_TYPES) []const u8 {
    return switch (t) {
        .FATAL => "CRASH_FATAL",
    };
}

// EngineCtx
// send events with ctx.SharedEvent

pub const GameRulesChecker = struct {
    engineCtx: *EngineCtx,

    const MAX_SAFE_VEL_Y = 3.0;
    const MAX_SAFE_VEL_X = 2.0;
    const MAX_SAFE_ROT = 5.0;

    pub fn checkLanding(self: *GameRulesChecker, velX: f32, velY: f32, rotationAngle: f32, terrainBonus: i32) !LANDING_TYPES {
        _ = terrainBonus;
        const absVX = @abs(velX);
        const absVY = @abs(velY);
        const absRot = @abs(rotationAngle);

        if (absVX <= 15.0 and absVY <= 20.5 and absRot <= 5.0) {
            try self.engineCtx.sharedEvent.fireEvent(
                landingRuleToString(.PERFECT),
            );
            // SEND BONUS indicator, as we process events bottom down (1st then last)
            try self.engineCtx.sharedEvent.fireEvent("0");
            return LANDING_TYPES.PERFECT;
        }

        if (absVX <= 2.5 and absVY <= 3.5 and absRot <= 5.0) {
            try self.engineCtx.sharedEvent.fireEvent(
                landingRuleToString(.OKAY),
            );
            try self.engineCtx.sharedEvent.fireEvent("0"); // terrainBonus
            return LANDING_TYPES.OKAY;
        }

        return LANDING_TYPES.CRASH;
        // try self.engineCtx.sharedEvent.fireEvent(
        //     landingRuleToString(.MAROONED),
        // );

    }

    pub fn checkCrash(self: *GameRulesChecker) !void {
        try self.engineCtx.sharedEvent.fireEvent(crashRuleToString(CRASH_TYPES.FATAL));
    }
};
