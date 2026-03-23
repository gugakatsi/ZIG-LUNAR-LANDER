const std = @import("std");

const engine = @import("engine");
const SceneManager = engine.SceneManager;
const SceneVtable = SceneManager.SceneVTable;
const Scene = SceneManager.Scene;

const State = engine.StateMachine.State;

const SceneContext = @import("./game-manager.zig").SceneContext;

const GameScenes = @import("./game-scenes.zig");

// TODO dealloc with allocator each scene at the end of the game!!!
// One other option::

// fn destroy(ptr: *anyopaque, allocator: std.mem.Allocator) void {
//     const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));
//     self.deinit();
//     allocator.destroy(self);
// }

pub fn GameSceneMapper(state: State, ctx: *SceneContext) !Scene {
    if (std.mem.eql(u8, state.id, "floatingMenu")) {
        const sceneObj = try ctx.gameCtx.gpaAllocator.create(GameScenes.FloatingMenu.FloatingMenuScene);
        sceneObj.* = .{
            .sceneCtx = ctx,
        };

        return Scene{
            .ptr = sceneObj,
            .vtable = &GameScenes.FloatingMenu.FloatingMenuScene.vtable,
        };
    } else if (std.mem.eql(u8, state.id, "highScores")) {
        return error.NoSuchSceneVTable;
    } else if (std.mem.eql(u8, state.id, "playing")) {
        const sceneObj = try ctx.gameCtx.gpaAllocator.create(GameScenes.Playing.PlayingScene);
        sceneObj.* = .{
            .sceneCtx = ctx,
        };

        return Scene{
            .ptr = sceneObj,
            .vtable = &GameScenes.Playing.PlayingScene.vtable,
        };
    } else if (std.mem.eql(u8, state.id, "replaying")) {
        return error.NoSuchSceneVTable;
    }

    return error.NoSuchSceneVTable;
}
