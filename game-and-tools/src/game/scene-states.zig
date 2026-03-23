const std = @import("std");

// engine
const engine = @import("engine");

// StateMachine
const StateMachine = engine.StateMachine.StateMachine;
const stateMachine = engine.StateMachine;

const State = stateMachine.State;
const Transition = stateMachine.Transition;

// TODO: 1. Hashmap id based in SceneManager 2. Refactor circ refs to IDs in hash

// States
// FLOATING MENU
pub const floatingMenuTransitions = [_]Transition{
    .{ .event = "sceneHighScores", .to = "highScores" },
    .{ .event = "scenePlaying", .to = "playing" },
};

pub const floatingMenu = State{
    .id = "floatingMenu",
    .transitions = &floatingMenuTransitions,
};

pub const highScoresTransitions = [_]Transition{
    .{ .event = "sceneFloatingMenu", .to = "floatingMenu" },
};

pub const highScores = State{
    .id = "highScores",
    .transitions = &highScoresTransitions,
};

pub const playingTransitions = [_]Transition{
    .{ .event = "sceneFloatingMenu", .to = "floatingMenu" },
    .{ .event = "sceneReplaying", .to = "replaying" },
};

pub const playing = State{
    .id = "playing",
    .transitions = &playingTransitions,
};

pub const replayingTransitions = [_]Transition{
    .{ .event = "sceneFloatingMenu", .to = "floatingMenu" },
};

pub const replaying = State{
    .id = "replaying",
    .transitions = &replayingTransitions,
};

// StateMapping helper
pub fn getStateForSceneResolver(ctx: *anyopaque, scene: []const u8) State {
    _ = ctx;
    if (std.mem.eql(u8, scene, "floatingMenu")) {
        return floatingMenu;
    } else if (std.mem.eql(u8, scene, "highScores")) {
        return highScores;
    } else if (std.mem.eql(u8, scene, "playing")) {
        return playing;
    } else if (std.mem.eql(u8, scene, "replaying")) {
        return replaying;
    }

    // defaultScene
    return floatingMenu;
}

pub fn getEventNameForSceneEvent(ctx: *anyopaque, event: []const u8) ![]const u8 {
    _ = ctx;
    if (std.mem.eql(u8, event, "SCENE_CHANGE_FLOATING_MENU")) {
        return "sceneFloatingMenu";
    } else if (std.mem.eql(u8, event, "SCENE_CHANGE_PLAYING")) {
        return "scenePlaying";
    } else if (std.mem.eql(u8, event, "SCENE_CHANGE_HIGH_SCORES")) {
        return "sceneHighScores";
    } else if (std.mem.eql(u8, event, "SCENE_CHANGE_REPLAYING")) {
        return "sceneReplaying";
    }

    std.debug.print("ERROR FOR {s}", .{event});
    return error.NoEventForSuchCommand;
}

const testing = std.testing;

test "getStateForScene returns floatingMenu" {
    const state = try getStateForSceneResolver(undefined, "floatingMenu");

    try testing.expectEqualStrings("idle", state.id);
    try testing.expectEqual(@as(usize, 2), state.transitions.len);
}

test "getStateForScene returns highScores" {
    const state = try getStateForSceneResolver(undefined, "highScores");

    try testing.expectEqualStrings("run", state.id);
    try testing.expectEqual(@as(usize, 1), state.transitions.len);
}

test "getStateForScene returns playing" {
    const state = try getStateForSceneResolver(undefined, "playing");

    try testing.expectEqualStrings("run", state.id);
    try testing.expectEqual(@as(usize, 2), state.transitions.len);
}

test "getStateForScene returns replaying" {
    const state = try getStateForSceneResolver(undefined, "replaying");

    try testing.expectEqualStrings("run", state.id);
    try testing.expectEqual(@as(usize, 1), state.transitions.len);
}

test "invalid scene returns error" {
    try testing.expectError(error.InvalidScene, getStateForSceneResolver(undefined, "invalidScene"));
}
