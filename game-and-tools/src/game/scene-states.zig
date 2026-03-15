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
const floatingMenuTransitions = [_]Transition{
    .{
        .event = "sceneHighScores",
        .to = "highScores",
    },
    .{
        .event = "scenePlaying",
        .to = "playing",
    },
};
const floatingMenu = State{
    .id = "idle",
    .transitions = &floatingMenuTransitions,
};

// HIGH SCORES MENU
const highScoresTransitions = [_]Transition{
    .{
        .event = "sceneFloatingMenu",
        .to = "floatingMenu",
    },
};
const highScores = State{
    .id = "run",
    .transitions = &highScoresTransitions,
};

// PLAYING
const playingTransitions = [_]Transition{
    .{
        .event = "sceneFloatingMenu",
        .to = "floatingMenu",
    },
    .{
        .event = "sceneReplaying",
        .to = "replaying",
    },
};
const playing = State{
    .id = "run",
    .transitions = &playingTransitions,
};

// REPLAYING
const replayingTransitions = [_]Transition{
    .{
        .event = "sceneFloatingMenu",
        .to = "floatingMenu",
    },
};
const replaying = State{
    .id = "run",
    .transitions = &replayingTransitions,
};

// StateMapping helper
pub fn getStateForSceneResolver(ctx: *anyopaque, scene: []const u8) !State {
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

    return error.InvalidScene;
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
