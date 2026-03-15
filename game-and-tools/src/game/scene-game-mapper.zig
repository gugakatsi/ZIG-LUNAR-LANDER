const std = @import("std");

const engine = @import("engine");
const SceneManager = engine.SceneManager;
const SceneVtable = SceneManager.SceneVTable;
const Scene = SceneManager.Scene;

const State = engine.StateMachine.State;

const SceneContext = @import("./game-manager.zig").SceneContext;

const GameScenes = @import("./game-scenes.zig");

pub fn GameSceneMapper(state: State, ctx: SceneContext) !Scene {
    if (std.mem.eql(u8, state.id, "floatingMenu")) {
        const sceneObj: GameScenes.FloatingMenu.FloatingMenuScene = GameScenes.FloatingMenu.FloatingMenuScene{
            .sceneCtx = ctx,
        };
        const scene: Scene = Scene{
            .ptr = &sceneObj,
            .vtable = &GameScenes.FloatingMenu.FloatingMenuScene.vtable,
        };
        return scene;
    } else if (std.mem.eql(u8, state.id, "highScores")) {
        return error.NoSuchSceneVTable;
    } else if (std.mem.eql(u8, state.id, "playing")) {
        return error.NoSuchSceneVTable;
    } else if (std.mem.eql(u8, state.id, "replaying")) {
        return error.NoSuchSceneVTable;
    }

    return error.NoSuchSceneVTable;
}
