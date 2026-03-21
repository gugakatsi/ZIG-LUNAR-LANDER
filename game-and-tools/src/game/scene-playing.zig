// scene-playing.zig
// playing scene, spawns ship and it's ui, and all the game logic here, consider this whole scene data must be copiable to another scene for some purposes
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

const PlayingScene = struct {
    sceneCtx: SceneContext = undefined,

    ship: Ship.Ship = undefined,
    shipUi: ShipUi.ShipUi = undefined,
    map: MapView.MapView = undefined,
    stars: StarObjBackground = undefined,

    gameRulesChecker: game_core.GameRules.GameRulesChecker = undefined,
    gameScores: game_core.GameScores.GameScores = undefined,

    shouldRecordFrames: bool = true,

    fn init(ptr: *anyopaque) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));

        // Game rules checker and GameScores
        self.gameRulesChecker = game_core.GameRules.GameRulesChecker {
            .engineCtx = self.sceneCtx.engineCtx,
        };
        self.gameScores = game_core.GameScores.GameScores{};
        self.gameScores.init(self.sceneCtx.engineCtx.allocators.gpa);

        // Set ship coords
        self.ship.transform.xv = 50;
        self.ship.transform.yv = 50;
        self.ship.transform.rotationV = 0;
        self.ship.syncShipAndEngine();
    }

    fn update(ptr: *anyopaque, dt: f32) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));
        self.sceneCtx.shipUi.vs = self.sceneCtx.ship.shipEngine.velX;
        self.sceneCtx.shipUi.hs = self.sceneCtx.ship.shipEngine.velY;
        try self.sceneCtx.shipUi.refresh();

        try self.ship.update(dt);
        try self.shipUi.update(dt);
        try self.map.update(0, dt);
        try self.stars.update(dt);

        // Collision and landing checking
        self.checkShipAndTerrainCollision();

        // Capture frame record for replay
        if (self.shouldRecordFrames) {
            self.sceneCtx.frameRecorder.addFrame(FrameRecorder.SceneFrame{
                .shipX = self.ship.transform.xv,
                .shipY = self.ship.transform.yv,
                .shipRotation = self.ship.transform.rotationV,
                // Engine
                .shipVX = self.ship.shipEngine.velX,
                .shipVY = self.ship.shipEngine.velY,
                .maxHSpeed = self.ship.shipEngine.maxHSpeed,
                .maxVSpeed = self.ship.shipEngine.maxVSpeed,
                .currentVSpeed = self.ship.shipEngine.currentVSpeed,
                .currentHSpeed = self.ship.shipEngine.currentHSpeed,
                .currentRotationAngle = self.ship.shipEngine.currentRotationAngle,
                .rotationSpeed = self.ship.shipEngine.rotationSpeed,
                .maxRotation = self.ship.shipEngine.maxRotation,
                .thrustPower = self.ship.shipEngine.thrustPower,
            });
        }
    }

    // TODO: optimize with indexes, of active right/left chunks
    fn checkShipAndTerrainCollision(self: *PlayingScene) void {
        if (self.sceneCtx.terrain) |*terrain| {
            for (terrain.rightChunks) |rightChunk| {
                if (rightChunk.active and (SimplePhysics.SimplePhysics.pointsVsLine(self.ship.colliderObject.points.items, SimplePhysics.Coll_Shape_Line {
                    .coords1 = .{
                        .x = rightChunk.x1,
                        .y = rightChunk.y1,
                    },
                    .coords2 = .{
                        .x = rightChunk.x2,
                        .y = rightChunk.y2,
                    },
                    .thickness = 0,
                }))) {
                    // check for landing
                    // check for crash
                }
            }
            for (terrain.leftChunks) |leftChunk| {
                if (leftChunk.active and (SimplePhysics.SimplePhysics.pointsVsLine(points: *const Coll_Shape_Points, line: *const Coll_Shape_Line))) {
                    // check for landing
                    // check for crash
                }
            }
        }
    }

    fn render(ptr: *anyopaque) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));
        try self.ship.render();
        try self.shipUi.render();
        try self.stars.render();
        try self.map.render();
    }

    const vtable = SceneVTable{
        .init = init,
        .update = update,
        .render = render,
    };
};
