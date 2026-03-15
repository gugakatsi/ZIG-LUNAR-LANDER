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
const StarObjBackground = game_core.CosmeticStarBackground.StartBackgroundAnimationObj;
const MapView = game_core.MapView;

// SceneManager
const SceneManager = engine.SceneManager;

const GameContext = @import("./main-game.zig");

// As sharedContext for scenes (engineCtx, maybe ship and terrain such data)
// Passed each scene, scenes use enginneCtx.sharedEvent ( to msg with parent, like 'END_SCENE' )
pub const SceneContext = struct {
    gameCtx: GameContext.MainGame = undefined,
    engineCtx: EngineCtx = undefined,
    ship: ?Ship.Ship = undefined,
    background: ?StarObjBackground = undefined,
    terrain: ?MapView.MapView = undefined,
};

pub const GameManager = struct {
    // debug
    debugScene: bool = false,
    debugSceneState: stateMachine.State = undefined,

    // GameContext
    gameContext: GameContext.MainGame = undefined,

    // SceneContext
    sceneContext: SceneContext = undefined,

    // Scenes
    mainMenuScene: i32 = undefined,
    highScoresScene: i32 = undefined,
    playScene: i32 = undefined,
    replayScene: i32 = undefined,

    pub fn init() void {}

    pub fn loop(self: *GameManager) !void {
        std.debug.print("REACHED LOOP", .{});
        while (!self.windowWrapper.shouldClose()) {
            const dt = self.windowWrapper.getFrameTime();

            // TOOD manually update gameDebugMenu
            self.gameDebugMenu.fps = @as(f32, @floatFromInt(self.windowWrapper.getFps()));
            self.gameDebugMenu.velX = self.ship.shipEngine.velX;
            self.gameDebugMenu.velY = self.ship.shipEngine.velY;
            self.gameDebugMenu.refresh();

            // scene update()

            // draw
            DrawManager.beginFrame();
            defer DrawManager.endFrame();
            DrawManager.clearBackground();
            // std.debug.print("REACHED BEFORE DRAW SCOPE", .{});
            {
                // scene render()
                try self.flushRenderQueue();
            }
        }
    }

    pub fn flushRenderQueue(self: *GameManager) !void {
        for (self.rendererQueue.queue.items) |cmd| {
            try Renderer.render(&cmd.data, false);
        }

        self.rendererQueue.queue.clearRetainingCapacity();
    }

    pub fn deinit() void {}
};
