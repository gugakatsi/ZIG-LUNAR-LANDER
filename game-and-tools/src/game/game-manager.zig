const std = @import("std");

const engine = @import("engine");
const game_core = @import("game-core");

// Engine init
const EngineCtx = engine.engineContext.EngineContext;
const EngineAllocators = engine.engineContext.Allocators;

// Render
const Renderer = engine.renderer.Renderer;
const RendererQueue = engine.rendererQueue.RendererQueue;
const RendererCommand = engine.rendererQueue.RenderCommand;

// Draw Manager
const DrawManager = engine.DrawManager.DrawManager;
// color
const Color = engine.color.Color;
// Audio
const AudioRenderer = engine.audioRenderer.AudioRenderer;
// Physics
const SimplePhysics = engine.physics;
// InputManager
const InputManager = engine.inputManager.InputManager;
const inputManager = engine.inputManager;
// ResManager
const ResManager = engine.resManager.ResManager;
const resManager = engine.resManager;
// StateMachine
const StateMachine = engine.StateMachine.StateMachine;
const stateMachine = engine.StateMachine;
// Camera
const CameraWrapper = engine.camera.CameraWrapper;
const CameraConfig = engine.camera.CameraConfig;
// Window wrapper
const WindowWrapper = engine.WindowWrapper.WindowWrapper;
const WindowConfig = engine.WindowWrapper.ScreenConfig;
// Debuglog
const DebugLog = engine.DebugLog.DebugLog;
const DebugOpts = engine.debugOpts.DebugOptions;

// Chelper
const CHelper = engine.cHelpers.CHelpers;

// GAME OBJS (Ship and animation)
const Ship = game_core.Ship;
const ShipEngine = game_core.ShipEngine;
const MapView = game_core.MapView;
const ShipUi = game_core.ShipUi.ShipUi;
const StarObjBackground = game_core.CosmeticStarBackground.StartBackgroundAnimationObj;

// SceneManager
const SceneManager = engine.SceneManager;

const GameContext = @import("./game-context.zig").GameContext;

// GameStates
const GameStates = @import("./scene-states.zig");

// GameScenes
const GameScenes = @import("./game-scenes.zig");
const GameScenesMapper = @import("./scene-game-mapper.zig");

// Frame recorder
const FrameRecorder = game_core.ReplayRecord.SceneFrameRingBuffer;

// As sharedContext for scenes (engineCtx, maybe ship and terrain such data)
// Passed each scene, scenes use enginneCtx.sharedEvent ( to msg with parent, like 'END_SCENE' )
pub const SceneContext = struct {
    gameCtx: *GameContext = undefined,
    engineCtx: *EngineCtx = undefined,
    ship: ?*Ship.Ship = null,
    fuel: f32 = -1,
    shipUi: ?*ShipUi = null,
    starObjBackground: ?*StarObjBackground = null,
    background: ?*StarObjBackground = null,
    terrain: ?*MapView.MapView = null,
    frameRecorder: *FrameRecorder,
};

pub const GameManager = struct {
    // debug
    debugScene: bool = false,
    debugSceneState: ?stateMachine.State = GameStates.floatingMenu,

    // GameContext
    gameContext: *GameContext = undefined,

    // SceneContext
    sceneContext: SceneContext = undefined,

    // StateMachine
    ctx: u8 = 0,
    sceneStateMachine: stateMachine.StateMachine = undefined,

    // currentScene
    currentScene: SceneManager.Scene = undefined,
    gameScenesCache: GameScenesMapper.GameScenesCache = undefined,

    pub fn init(self: *GameManager, gameContext: *GameContext) !void {
        std.debug.print("GAME_MANAGEER INIT\n", .{});
        // GameCtx
        self.gameContext = gameContext;
        self.gameScenesCache = GameScenesMapper.GameScenesCache{ .allocator = self.gameContext.gpaAllocator };

        // SceneCtx
        self.sceneContext = SceneContext{
            .engineCtx = &self.gameContext.engineCtx,
            .gameCtx = self.gameContext,
            .ship = null,
            .background = null,
            .terrain = null,
            .frameRecorder = &self.gameContext.frameRecorder,
        };

        std.debug.print("BEFORE FSM INIT\n", .{});
        // SceneStateMachine
        const currentState = if (self.debugScene) self.debugSceneState else GameStates.floatingMenu;
        if (currentState) |state| {
            self.sceneStateMachine = stateMachine.StateMachine{
                .current = state,
                .ctx = &self.ctx,
                .getStateForId = GameStates.getStateForSceneResolver,
            };

            self.gameContext.gameEventsProcessor.ctx = self;
            self.gameContext.gameEventsProcessor.onShipCommand = GameManager.processGameEvents;
            self.gameContext.gameEventsProcessor.onSceneChangeCommand = GameManager.processGameEvents;
            self.gameContext.gameEventsProcessor.onLandingCommand = GameManager.processGameEvents;

            // SceneManager init
            self.currentScene = try GameScenesMapper.GameSceneMapper(state, &self.sceneContext, &self.gameScenesCache);
            self.gameContext.sceneManager.changeScene(self.currentScene);
            std.debug.print("SCENE FSM {any} \n", .{self.currentScene});
            try self.gameContext.sceneManager.init();
            try self.loop();
            std.debug.print("REACHED INIT SCENE 1st", .{});
        } else {
            std.debug.print("[ERROR]: no state found for initialisation. \n", .{});
            return error.NoInitialScene;
        }
    }

    pub fn loop(self: *GameManager) !void {
        while (!WindowWrapper.windowShouldClose()) {
            try self.gameContext.gameEventsProcessor.processEvents();
            const dt = self.gameContext.windowWrapper.getFrameTime();

            self.gameContext.gameDebugMenu.fps =
                @as(f32, @floatFromInt(self.gameContext.windowWrapper.getFps()));
            self.gameContext.gameDebugMenu.refresh();

            try self.gameContext.sceneManager.update(dt);

            DrawManager.beginFrame();
            defer DrawManager.endFrame();
            DrawManager.clearBackground();

            // update camera FIRST
            try self.gameContext.sceneManager.onCamera();

            // WORLD PASS
            self.sceneContext.gameCtx.camera.begin();

            try self.gameContext.sceneManager.render();
            try self.flushRenderQueue();

            self.sceneContext.gameCtx.camera.end();

            // UI PASS
            try self.gameContext.sceneManager.renderUI();
            try self.flushRenderQueue();
        }
    }

    pub fn processGameEvents(ctx: *anyopaque, event: []const u8) !void {
        const self: *GameManager = @ptrCast(@alignCast(ctx));

        // SCENE
        if (std.mem.startsWith(u8, event, "SCENE")) {
            // CHANGE_SCENE_PLAYING
            // CHANGE_SCENE_HIGH_SCORES
            // CHANGE_SCENE_REPLAY
            // CHANGE_SCENE_FLOATING_MENU
            const sceneEvent = try GameStates.getEventNameForSceneEvent(undefined, event);
            try self.sceneStateMachine.handleEvent(sceneEvent);
            const nextState = self.sceneStateMachine.current;
            std.debug.print("CURRENT_STATE {s}", .{nextState.id});
            self.currentScene = try GameScenesMapper.GameSceneMapper(nextState, &self.sceneContext, &self.gameScenesCache);
            self.gameContext.sceneManager.changeScene(self.currentScene);
            std.debug.print("SCENE_MNGR CURRENT {any} \n", .{self.currentScene});
            try self.gameContext.sceneManager.init();
            return;
        }

        // SHIP and THURST ETC...
        if (std.mem.startsWith(u8, event, "SHIP")) {
            // THURST
            if (std.mem.eql(u8, event, "SHIP_THRUST")) {
                // try self.sceneContext.gameCtx.audioRenderer.playAudio(self.sceneContext.gameCtx.thurstSound);
            }
            return;
        }

        // LANDING and SCORES
        if (std.mem.startsWith(u8, event, "LE")) {
            var score: i32 = 0;

            if (std.mem.eql(u8, event, "LE_PERFECT")) {
                score = 100;

                self.gameContext.gameScores.addTempScore(score);
            } else if (std.mem.eql(u8, event, "LE_OKAY")) {
                score = 50;
                self.gameContext.gameScores.addTempScore(score);
            } else if (std.mem.eql(u8, event, "LE_CRASH")) {
                // try self.gameContext.audioRenderer.playAudio(self.gameContext.thurstSound);
                self.gameContext.gameScores.resetTempScore();
                return;
            } else {
                return error.NoSuchLandingEvent;
            }

            // PERFECT
            // OKAY
            // CRASH
        }
    }

    pub fn flushRenderQueue(self: *GameManager) !void {
        for (self.gameContext.rendererQueue.queue.items) |cmd| {
            try Renderer.render(&cmd.data, false);
        }

        self.gameContext.rendererQueue.queue.clearRetainingCapacity();
    }

    pub fn deinit(self: *GameManager) void {
        self.gameContext.deinit();
        self.gameScenesCache.deinit();
    }
};
