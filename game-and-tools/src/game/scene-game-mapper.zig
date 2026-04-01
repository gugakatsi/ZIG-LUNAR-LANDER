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

pub const GameScenesCache = struct {
    allocator: std.mem.Allocator,
    floatingMenu: ?*GameScenes.FloatingMenu.FloatingMenuScene = null,
    playing: ?*GameScenes.Playing.PlayingScene = null,
    replaying: ?*GameScenes.SceneReplay.SceneReplay = null,
    highScores: ?*GameScenes.FloatingMenu.FloatingMenuScene = null,

    pub fn deinit(self: *GameScenesCache) void {
        if (self.floatingMenu) |floatingMenuScene| {
            floatingMenuScene.deinit();
            self.allocator.destroy(floatingMenuScene);
        }
        if (self.playing) |playingScene| {
            playingScene.deinit();
            self.allocator.destroy(playingScene);
        }
        if (self.replaying) |replayingScene| {
            replayingScene.deinit();
            self.allocator.destroy(replayingScene);
        }
    }
};

pub fn GameSceneMapper(state: State, ctx: *SceneContext, cache: *GameScenesCache) !Scene {
    if (std.mem.eql(u8, state.id, "floatingMenu")) {
        if (cache.floatingMenu) |sceneObj| {
            return Scene{
                .ptr = sceneObj,
                .vtable = &GameScenes.FloatingMenu.FloatingMenuScene.vtable,
            };
        }

        const sceneObj = try ctx.gameCtx.gpaAllocator.create(GameScenes.FloatingMenu.FloatingMenuScene);
        sceneObj.* = .{
            .sceneCtx = ctx,
        };
        cache.floatingMenu = sceneObj;

        return Scene{
            .ptr = sceneObj,
            .vtable = &GameScenes.FloatingMenu.FloatingMenuScene.vtable,
        };
    } else if (std.mem.eql(u8, state.id, "playing")) {
        if (cache.playing) |sceneObj| {
            return Scene{
                .ptr = sceneObj,
                .vtable = &GameScenes.Playing.PlayingScene.vtable,
            };
        }

        const sceneObj = try ctx.gameCtx.gpaAllocator.create(GameScenes.Playing.PlayingScene);
        sceneObj.* = .{
            .sceneCtx = ctx,
        };
        cache.playing = sceneObj;

        return Scene{
            .ptr = sceneObj,
            .vtable = &GameScenes.Playing.PlayingScene.vtable,
        };
    } else if (std.mem.eql(u8, state.id, "highScores")) {
        return error.NoSuchSceneVTable;
    } else if (std.mem.eql(u8, state.id, "replaying")) {
        if (cache.replaying) |sceneObj| {
            return Scene{
                .ptr = sceneObj,
                .vtable = &GameScenes.SceneReplay.SceneReplay.vtable,
            };
        }

        const sceneObj = try ctx.gameCtx.gpaAllocator.create(GameScenes.SceneReplay.SceneReplay);
        sceneObj.* = .{
            .sceneCtx = ctx,
        };
        cache.replaying = sceneObj;

        return Scene{
            .ptr = sceneObj,
            .vtable = &GameScenes.SceneReplay.SceneReplay.vtable,
        };
    }

    return error.NoSuchSceneVTable;
}
