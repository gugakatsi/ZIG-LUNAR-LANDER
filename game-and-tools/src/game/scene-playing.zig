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

pub const PlayingScene = struct {
    cached: bool = false,
    sceneCtx: *SceneContext = undefined,

    crashingShipAnim: ?CrashingShip.CrashShipAnim = null,

    shouldRecordFrames: bool = true,

    // FIXME: later
    label: DimmingLabel = undefined,

    showBonusLabel: bool = false,
    bonusLabel: [:0]const u8 = undefined,
    bonusLabelBuffer: [64:0]u8 = undefined,
    showCrashLabel: bool = false,
    crashLabel: [:0]const u8 = undefined,
    crashLabelBuffer: [64:0]u8 = undefined,

    pendingSceneChange: bool = false,
    pendingSceneTimer: f32 = 1.0,

    fn init(ptr: *anyopaque) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));

        if (self.cached) {
            // camera reset
            self.sceneCtx.gameCtx.camera.camera.target.y = 0;
            self.sceneCtx.gameCtx.camera.camera.target.x = 0;
            self.sceneCtx.gameCtx.camera.zoom(1.0);
            // Set ship coords
            self.crashingShipAnim = null;
            self.showBonusLabel = false;
            self.showCrashLabel = false;
            self.pendingSceneChange = false;
            self.pendingSceneTimer = 20.5;
            if (self.sceneCtx.ship) |ship| {
                ship.shipEngine.x = 50;
                ship.shipEngine.y = 50;
                ship.transform.xv = 50;
                ship.transform.yv = 50;
                ship.transform.rotationV = 0;
                ship.shipEngine.reset();
                ship.syncShipAndEngine();
            }
            return;
        }

        // Label gui
        self.label = DimmingLabel{
            .rendererQueue = self.sceneCtx.engineCtx.rendererQueue,
            .text = "",
            .fontSize = 50.0,
            .font = self.sceneCtx.gameCtx.spaceFont,
            .x = 500,
            .y = 500,
            .w = 100,
            .h = 20,
            .debug = false,
            .animating = true,
        };

        // C-Labels
        self.crashLabel = try CHelper.toCStackString(&self.crashLabelBuffer, "CRASHED");
        self.label.text = self.crashLabel;

        // Set ship coords
        if (self.sceneCtx.ship) |ship| {
            ship.shipEngine.fuelEnabled = true;
            ship.shipEngine.x = 50;
            ship.shipEngine.y = 50;
            ship.transform.xv = 50;
            ship.transform.yv = 50;
            ship.transform.rotationV = 0;
            ship.shipEngine.reset();
            ship.syncShipAndEngine();
        }

        self.cached = true;
        std.debug.print("SHIP PLAYING", .{});
    }

    fn update(ptr: *anyopaque, dt: f32) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));

        // Force exit to main menu by user
        if (self.sceneCtx.engineCtx.inputManager.isKeyPressed(inputManager.RayKey.getKeyEscape())) {
            try self.sceneCtx.engineCtx.sharedEvent.fireEvent("SCENE_CHANGE_FLOATING_MENU");
            return;
        }

        // ChangeScene
        if (self.pendingSceneChange) {
            // save fuel ugly but okay
            self.sceneCtx.fuel = self.sceneCtx.ship.?.shipEngine.fuel;
            //
            self.pendingSceneTimer = self.pendingSceneTimer - dt;
            if (self.pendingSceneTimer <= 0) {
                // send event via SharedEvent
                try self.sceneCtx.engineCtx.sharedEvent.fireEvent("SCENE_CHANGE_REPLAYING");
                return;
            }
            if (self.sceneCtx.engineCtx.inputManager.isKeyPressed(inputManager.RayKey.getKeyEnter())) {
                try self.sceneCtx.engineCtx.sharedEvent.fireEvent("SCENE_CHANGE_FLOATING_MENU");
                return;
            }

            if (self.crashingShipAnim) |*crashingShipAnim| {
                // crash anim
                crashingShipAnim.update(dt);
                if (self.sceneCtx.background) |background| {
                    try background.update(dt);
                }
                //
            }

            return;
        }

        if (self.sceneCtx.shipUi) |shipUi| {
            if (self.sceneCtx.ship) |ship| {
                if (self.sceneCtx.background) |background| {
                    if (self.sceneCtx.terrain) |map| {
                        // Update Ship UI
                        shipUi.fuelTotal = ship.shipEngine.fuel;
                        shipUi.vs = ship.shipEngine.velY;
                        shipUi.hs = ship.shipEngine.velX;
                        shipUi.scoreTotal = self.sceneCtx.gameCtx.gameScores.tempScore;
                        const alt = self.calculateShipAltitude();
                        shipUi.alt = alt;
                        try shipUi.refresh();

                        if (@abs(alt) < 150 and self.sceneCtx.gameCtx.camera.config.zoom == 1.0) {
                            // zoom on ship
                            self.sceneCtx.gameCtx.camera.camera.target.y = ship.transform.yv - 100;
                            self.sceneCtx.gameCtx.camera.camera.target.x = ship.transform.xv - 200;
                            self.sceneCtx.gameCtx.camera.zoom(2.0);
                        } else if (@abs(alt) > 150 and self.sceneCtx.gameCtx.camera.config.zoom == 2.0) {
                            self.sceneCtx.gameCtx.camera.camera.target.y = 0;
                            self.sceneCtx.gameCtx.camera.camera.target.x = 0;
                            self.sceneCtx.gameCtx.camera.zoom(1.0);
                            // zomom out
                        }

                        try ship.update(dt);
                        try self.sceneCtx.gameCtx.physics.applyGravity(&ship.shipEngine.velY, dt);
                        try shipUi.update(dt);
                        try map.update(@as(i32, @intFromFloat(self.sceneCtx.gameCtx.camera.camera.target.x)), dt);
                        try background.update(dt);

                        // Collision and landing checking
                        try self.checkShipAndTerrainCollision();

                        // Capture frame record for replay
                        if (self.shouldRecordFrames and self.pendingSceneChange == false) {
                            try self.sceneCtx.frameRecorder.addFrame(FrameRecorder.SceneFrame{
                                .shipX = ship.transform.xv,
                                .shipY = ship.transform.yv,
                                .shipRotation = ship.transform.rotationV,
                                // Engine
                                .shipVX = ship.shipEngine.velX,
                                .shipVY = ship.shipEngine.velY,
                                .altitude = alt,
                                .maxHSpeed = ship.shipEngine.maxHSpeed,
                                .maxVSpeed = ship.shipEngine.maxVSpeed,
                                .currentVSpeed = ship.shipEngine.currentVSpeed,
                                .currentHSpeed = ship.shipEngine.currentHSpeed,
                                .currentRotationAngle = ship.shipEngine.currentRotationAngle,
                                .rotationSpeed = ship.shipEngine.rotationSpeed,
                                .maxRotation = ship.shipEngine.maxRotation,
                                .thrustPower = ship.shipEngine.thrustPower,
                                .thrustAnimValue = ship.shipEngine.thrustAnimationValue,
                            });
                        }
                    }
                }
            }
        }
    }

    // TODO: optimize with indexes, of active right/left chunks
    fn checkShipAndTerrainCollision(self: *PlayingScene) !void {
        if (self.sceneCtx.terrain) |map| {
            try self.checkChunkForCollision(&map.rightChunks);
            try self.checkChunkForCollision(&map.leftChunks);
        }
    }

    fn checkChunkForCollision(self: *PlayingScene, terrainChunks: *std.ArrayList(TerrainChunkl.TerrainChunk)) !void {
        if (self.sceneCtx.ship) |ship| {
            for (terrainChunks.items) |chunk| {
                if (!chunk.visible) continue;

                for (chunk.chunk.items) |terrain| {
                    if (!self.isTerrainInShipRange(terrain)) continue;

                    const terrainShape = SimplePhysics.Coll_Shape_Line{
                        .coords1 = .{ .x = @as(f32, @floatFromInt(terrain.x1)), .y = @as(f32, @floatFromInt(terrain.y1)) },
                        .coords2 = .{ .x = @as(f32, @floatFromInt(terrain.x2)), .y = @as(f32, @floatFromInt(terrain.y2)) },
                    };

                    if (SimplePhysics.SimplePhysics.pointsVsLine(
                        &ship.colliderObject,
                        terrainShape,
                    )) {
                        std.debug.print(" YES COLLIDED", .{});
                        const landed = if (terrain.isPad) try self.sceneCtx.gameCtx.gameRulesChecker.checkLanding(
                            ship.shipEngine.velX,
                            ship.shipEngine.velY,
                            ship.transform.rotationV,
                            terrain.bonus,
                        ) else GameRulesChecker.LANDING_TYPES.CRASH;

                        std.debug.print("LANDING TYPE {any}", .{landed});

                        if (landed == GameRulesChecker.LANDING_TYPES.CRASH) {
                            // win
                            try self.sceneCtx.gameCtx.gameRulesChecker.checkCrash();
                            self.showCrashLabel = true;
                            self.pendingSceneChange = true;
                            self.crashingShipAnim = CrashingShip.CrashShipAnim{ .ship = ship, .rendererQueue = &self.sceneCtx.gameCtx.rendererQueue };
                            if (self.crashingShipAnim) |*crashShip| {
                                try crashShip.init();
                                try self.sceneCtx.gameCtx.audioRenderer.playAudio(self.sceneCtx.gameCtx.explosionSound);
                            }
                        } else {
                            const text = if (landed == GameRulesChecker.LANDING_TYPES.PERFECT) "PERFECT LAND - 200x points" else "OKAY LAND - 100x points";
                            self.bonusLabel = try CHelper.toCStackString(&self.bonusLabelBuffer, text);
                            self.showBonusLabel = true;
                            self.pendingSceneChange = true;
                        }

                        return;
                    }
                }
            }
        }
    }

    fn isTerrainInShipRange(self: *PlayingScene, terrain: game_core.TerrainGenerator.Terrain) bool {
        if (self.sceneCtx.ship) |ship| {
            const ship_x = ship.transform.xv;
            const min_x = @as(f32, @floatFromInt(@min(terrain.x1, terrain.x2)));
            const max_x = @as(f32, @floatFromInt(@max(terrain.x1, terrain.x2)));
            const padding = 50.0;

            return ship_x >= min_x - padding and ship_x <= max_x + padding;
        }
        return false;
    }

    pub fn calculateShipAltitude(self: *PlayingScene) f32 {
        const maybeTerrain = self.getClosestTerrainToShip();
        if (maybeTerrain) |terrain| {
            if (self.sceneCtx.ship) |ship| {
                return ship.transform.yv - self.getHighestPointOfTerrain(terrain);
            }
        }
        return 0;
    }

    pub fn getClosestTerrainToShip(self: *PlayingScene) ?game_core.TerrainGenerator.Terrain {
        if (self.sceneCtx.ship) |ship| {
            if (self.sceneCtx.terrain) |map| {
                const ship_x = ship.transform.xv;

                var found = false;
                var closest: game_core.TerrainGenerator.Terrain = undefined;
                var best_dist: f32 = std.math.inf(f32);

                // right chunks
                for (map.rightChunks.items) |chunk| {
                    if (!chunk.visible) continue;

                    for (chunk.chunk.items) |terrain| {
                        const min_x = @min(@as(f32, @floatFromInt(terrain.x1)), @as(f32, @floatFromInt(terrain.x2)));
                        const max_x = @max(@as(f32, @floatFromInt(terrain.x1)), @as(f32, @floatFromInt(terrain.x2)));

                        const dist: f32 = if (ship_x < min_x)
                            min_x - ship_x
                        else if (ship_x > max_x)
                            ship_x - max_x
                        else
                            0.0;

                        if (!found or dist < best_dist) {
                            found = true;
                            best_dist = dist;
                            closest = terrain;
                        }
                    }
                }

                // left chunks
                for (map.leftChunks.items) |chunk| {
                    if (!chunk.visible) continue;

                    for (chunk.chunk.items) |terrain| {
                        const min_x = @min(@as(f32, @floatFromInt(terrain.x1)), @as(f32, @floatFromInt(terrain.x2)));
                        const max_x = @max(@as(f32, @floatFromInt(terrain.x1)), @as(f32, @floatFromInt(terrain.x2)));

                        const dist: f32 = if (ship_x < min_x)
                            min_x - ship_x
                        else if (ship_x > max_x)
                            ship_x - max_x
                        else
                            0.0;

                        if (!found or dist < best_dist) {
                            found = true;
                            best_dist = dist;
                            closest = terrain;
                        }
                    }
                }

                return closest;
            }
        }
        return null;
    }

    pub fn getHighestPointOfTerrain(
        self: *PlayingScene,
        terrain: game_core.TerrainGenerator.Terrain,
    ) f32 {
        _ = self;
        return @min(@as(f32, @floatFromInt(terrain.y1)), @as(f32, @floatFromInt(terrain.y2)));
    }

    fn render(ptr: *anyopaque) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));

        if (self.sceneCtx.terrain) |map| {
            try map.render();
        }

        if (self.crashingShipAnim) |*crashShipAnim| {
            try crashShipAnim.render();
            return;
        }

        if (self.sceneCtx.ship) |ship| {
            try ship.render();
        }
    }

    fn renderUI(ptr: *anyopaque) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));

        if (self.sceneCtx.background) |background| {
            try background.render();
        }

        if (self.sceneCtx.shipUi) |shipUi| {
            try shipUi.render();
        }

        if (self.showBonusLabel or self.showCrashLabel) {
            self.label.text = if (self.showBonusLabel) self.bonusLabel else self.crashLabel;
            self.label.centerVertically(self.sceneCtx.gameCtx.screenHeight);
            self.label.centerHorizontally(self.sceneCtx.gameCtx.screenWidth);
            try self.label.render();
        }
    }

    fn onCamera(ptr: *anyopaque) !void {
        const self: *PlayingScene = @ptrCast(@alignCast(ptr));
        if (self.sceneCtx.ship) |ship| {
            const target = ship.transform.xv - @as(f32, @floatFromInt(self.sceneCtx.gameCtx.screenWidth)) * 0.25;
            if (target > self.sceneCtx.gameCtx.camera.camera.target.x) {
                self.sceneCtx.gameCtx.camera.camera.target.x = target;
            } else if (target < self.sceneCtx.gameCtx.camera.camera.target.x) {
                self.sceneCtx.gameCtx.camera.camera.target.x = target;
            }
        }
    }

    pub const vtable = SceneVTable{ .init = init, .update = update, .render = render, .renderUI = renderUI, .onCamera = onCamera };
};
