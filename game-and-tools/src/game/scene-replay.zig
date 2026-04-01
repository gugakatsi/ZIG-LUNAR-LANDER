// after playing animates label etc for landing success , takes copy of data from playing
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
// Tween
const Tween = engine.tween.Tween;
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

// GameObjects Test
// Cosmetic
const StarObj = game_core.CosmeticStar.StarCosmeticObj;
const StarObjBackground = game_core.CosmeticStarBackground.StartBackgroundAnimationObj;
// GAME_GUI
const DimmingLabel = game_core.DimmingLabel.DimmingLabel;
const ChooseNumberLabel = game_core.ChooseNumberLabel.ChooseNumberLabel;
const InGameIcon = game_core.Icons;
const IconLabel = game_core.InGameIconLabel;
const ShipUi = game_core.ShipUi;
// DEBUG MENUS
const GameDebugMenu = game_core.GameDebugMenu;
const EngineDebugMenu = game_core.EngineDebugMenu;
// GAME MAP (BASIC)
const MapView = game_core.MapView;
const TerrainChunkl = game_core.TerrainChunk;
// GAME OBJS (Ship and animation)
const Ship = game_core.Ship;
const ShipEngine = game_core.ShipEngine;
const FloatingShip = game_core.FloatingShipAnim;
const CrashingShip = game_core.CrashingShipAnim;

// SceneManager
const SceneManager = engine.SceneManager;
const SceneVTable = SceneManager.SceneVTable;

const SceneContext = @import("./game-manager.zig").SceneContext;

const FrameRecorder = game_core.ReplayRecord;

const GameRulesChecker = game_core.GameRules;
const GameScores = game_core.GameScores;

pub const SceneReplay = struct {
    cached: bool = false,
    sceneCtx: *SceneContext = undefined,

    // FIXME: later
    label: DimmingLabel = undefined,
    labelTitle: [:0]const u8 = undefined,
    labelBuffer: [64:0]u8 = undefined,

    // frames
    index: usize = 0,
    frameIndex: usize = 0,

    fn init(ptr: *anyopaque) !void {
        const self: *SceneReplay = @ptrCast(@alignCast(ptr));

        // camera reset
        self.sceneCtx.gameCtx.camera.camera.target.y = 0;
        self.sceneCtx.gameCtx.camera.camera.target.x = 0;
        self.sceneCtx.gameCtx.camera.zoom(1.0);

        // UI
        self.label = DimmingLabel{
            .rendererQueue = self.sceneCtx.engineCtx.rendererQueue,
            .text = "",
            .fontSize = 50.0,
            .font = self.sceneCtx.gameCtx.spaceFont,
            .x = 500,
            .y = 150,
            .w = 100,
            .h = 20,
            .debug = false,
            .animating = true,
        };

        // C-Labels
        self.labelTitle = try CHelper.toCStackString(&self.labelBuffer, "REPLAYING");
        self.label.text = self.labelTitle;
        self.label.centerHorizontally(self.sceneCtx.gameCtx.screenWidth);

        // frameIndex
        self.index = 0;
        self.frameIndex = self.sceneCtx.frameRecorder.getChronological(self.index);

        std.debug.print("FRAMES {any}", .{self.sceneCtx.frameRecorder.buffer.items.len});
    }

    fn update(ptr: *anyopaque, dt: f32) !void {
        const self: *SceneReplay = @ptrCast(@alignCast(ptr));
        // Enter to escape
        if (self.sceneCtx.engineCtx.inputManager.isKeyPressed(inputManager.RayKey.getKeyEnter())) {
            try self.sceneCtx.engineCtx.sharedEvent.fireEvent("SCENE_CHANGE_FLOATING_MENU");
            return;
        }
        // frameIndex
        if (self.index >= self.sceneCtx.frameRecorder.buffer.items.len - 1) {
            try self.sceneCtx.engineCtx.sharedEvent.fireEvent("SCENE_CHANGE_FLOATING_MENU");
            return;
        }
        // ui
        self.label.update(dt);
        if (self.sceneCtx.shipUi) |shipUi| {
            try shipUi.update(dt);
        }
        if (self.sceneCtx.background) |background| {
            try background.update(dt);
        }

        // ship
        if (self.sceneCtx.ship) |ship| {
            const frame: FrameRecorder.SceneFrame = self.sceneCtx.frameRecorder.buffer.items[self.frameIndex];
            // ship
            ship.transform.xv = frame.shipX;
            ship.transform.yv = frame.shipY;
            ship.transform.rotationV = frame.shipRotation;
            // shipEngine
            ship.shipEngine.x = frame.shipX;
            ship.shipEngine.y = frame.shipY;
            ship.shipEngine.currentHSpeed = frame.currentHSpeed;
            ship.shipEngine.currentVSpeed = frame.currentVSpeed;
            ship.shipEngine.currentRotationAngle = frame.currentRotationAngle;
            ship.shipEngine.velX = frame.shipVX;
            ship.shipEngine.velY = frame.shipVY;
            ship.shipEngine.thrustAnimationValue = frame.thrustAnimValue;
            ship.syncShipAndEngine();
            // inc frameIndex
            self.index = self.index + 1;
            self.frameIndex = self.sceneCtx.frameRecorder.getChronological(self.index);
        }
    }

    fn onCamera(ptr: *anyopaque) !void {
        const self: *SceneReplay = @ptrCast(@alignCast(ptr));
        if (self.sceneCtx.ship) |ship| {
            const target = ship.transform.xv - @as(f32, @floatFromInt(self.sceneCtx.gameCtx.screenWidth)) * 0.25;
            if (target > self.sceneCtx.gameCtx.camera.camera.target.x) {
                self.sceneCtx.gameCtx.camera.camera.target.x = target;
            } else if (target < self.sceneCtx.gameCtx.camera.camera.target.x) {
                self.sceneCtx.gameCtx.camera.camera.target.x = target;
            }
        }
    }

    fn render(ptr: *anyopaque) !void {
        const self: *SceneReplay = @ptrCast(@alignCast(ptr));

        if (self.sceneCtx.terrain) |map| {
            try map.render();
        }

        if (self.sceneCtx.ship) |ship| {
            try ship.render();
        }
    }

    fn renderUI(ptr: *anyopaque) !void {
        const self: *SceneReplay = @ptrCast(@alignCast(ptr));

        if (self.sceneCtx.background) |background| {
            try background.render();
        }

        if (self.sceneCtx.shipUi) |shipUi| {
            try shipUi.render();
        }

        try self.label.render();
    }

    pub const vtable = SceneVTable{ .init = init, .update = update, .render = render, .renderUI = renderUI, .onCamera = onCamera };
};
