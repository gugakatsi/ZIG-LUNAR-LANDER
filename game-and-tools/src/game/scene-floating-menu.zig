// scene-floating-menu.zig
// menu scene init(), update(), render()
// 1. inits playing scene's map, animates ship without ui that's all later might pass data to playing as its next in flow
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

pub const FloatingMenuScene = struct {
    cached: bool = false,
    sceneCtx: *SceneContext = undefined,

    ship: Ship.Ship = undefined,
    shipAnimation: FloatingShip.FloatingShipAnim = undefined,
    shipUi: ShipUi.ShipUi = undefined,
    goToHighScores: ?IconLabel.InGameIconLabel = undefined,
    chooseFuelLabel: ?ChooseNumberLabel = undefined,
    map: MapView.MapView = undefined,
    stars: StarObjBackground = undefined,

    // Refactor let, dimmingLabel handle it
    goToHighScoresBuffer: [64:0]u8 = undefined,
    chooseFuelLabelBuffer: [64:0]u8 = undefined,
    highScoresTitle: [:0]const u8 = undefined,
    chooseFuelTitle: [:0]const u8 = undefined,

    fn init(ptr: *anyopaque) !void {
        const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));

        if (self.cached) {
            // ship pos reset and stuff
            self.sceneCtx.gameCtx.camera.camera.target.x = 0;
            // ship ani reset
            self.shipAnimation.init(50, 200);
            // map reset
            self.map.deinit();
            try self.map.init(self.sceneCtx.gameCtx.engineCtx.allocators.gpa);
            return;
        }

        std.debug.print("Scene self: {*}\n", .{self});
        std.debug.print("Scene GameCtx ptr: {*}\n", .{self.sceneCtx.gameCtx});
        // std.debug.print("PTR {any}", .{self.sceneCtx.gameCtx});

        // std.debug.print("gameCtx.gpaAllocator = {any}\n", .{self.sceneCtx.gameCtx.gpaAllocator});
        std.debug.print("EngineCtx.allocators.gpa = {any}\n", .{self.sceneCtx.gameCtx.engineCtx.allocators.gpa});

        // Ship
        self.ship = Ship.Ship{
            .engineCtx = self.sceneCtx.engineCtx,
            .allocator = self.sceneCtx.gameCtx.engineCtx.allocators.gpa,
            .inputManager = self.sceneCtx.gameCtx.engineCtx.inputManager,
            .rendererQueue = self.sceneCtx.gameCtx.engineCtx.rendererQueue,
            .w = 9,
            .h = 9,
            .bodyRadius = 15,
            .transform = .{
                .xv = 150,
                .yv = 0,
                .rotationV = -45,
                .scale = undefined,
            },
            .thurstSound = self.sceneCtx.gameCtx.thurstSound,
        };
        // std.debug.print("ENGINE_CTX {any}", .{self.sceneCtx});
        try self.ship.init(self.sceneCtx.gameCtx.engineCtx.allocators.gpa);
        std.debug.print("Ship addr: {*}\n", .{&self.ship});

        self.shipAnimation = FloatingShip.FloatingShipAnim{
            .ship = &self.ship,
        };
        self.shipAnimation.init(50, 200);

        // ShipUi
        self.shipUi = ShipUi.ShipUi{
            .rendererQueue = self.sceneCtx.engineCtx.rendererQueue,
            .allocator = self.sceneCtx.engineCtx.allocators.gpa,
            .x = 0,
            .y = 132,
            .x1 = self.sceneCtx.gameCtx.screenWidth,
            .y2 = 132,
            .font = self.sceneCtx.gameCtx.spaceFont,
        };
        try self.shipUi.init(self.sceneCtx.engineCtx.allocators.gpa);

        // Gotohighscores
        if (self.sceneCtx.gameCtx.tabButtonTexture) |tabTexture| {
            self.highScoresTitle = std.fmt.bufPrintZ(&self.goToHighScoresBuffer, "PRESS TAB FOR SCORES {}", .{300}) catch return;
            self.goToHighScores = IconLabel.InGameIconLabel{
                .animating = true,
                .rendererQueue = self.sceneCtx.engineCtx.rendererQueue,
                .fontSize = 30,
                .transform = .{
                    .x = 400,
                    .y = 70,
                    .rotation = 0,
                    .scale = undefined,
                },
                .h = 50,
                .w = 50,
                .title = self.highScoresTitle,
                .iconColor = Color{
                    .a = 255,
                    .b = 255,
                    .g = 255,
                    .r = 255,
                },
                .textColor = Color{
                    .a = 255,
                    .b = 255,
                    .g = 255,
                    .r = 255,
                },
                .texture = tabTexture,
            };
            if (self.goToHighScores) |*goToHighScores| {
                goToHighScores.centerHorizontally(self.sceneCtx.gameCtx.screenWidth);
                goToHighScores.init();
            }
        }

        // HighScores label
        if (self.sceneCtx.gameCtx.upButtonTexture) |upButtonTexture| {
            if (self.sceneCtx.gameCtx.downButtonTexture) |downButtonTexture| {
                self.chooseFuelTitle = std.fmt.bufPrintZ(&self.chooseFuelLabelBuffer, "FUEL {}", .{1000}) catch return;
                self.chooseFuelLabel = ChooseNumberLabel{
                    .rendererQueue = self.sceneCtx.engineCtx.rendererQueue,
                    .font = self.sceneCtx.gameCtx.spaceFont,
                    .engineCtx = self.sceneCtx.engineCtx,
                    .value = 1000,
                    .w = 0,
                    .h = 0,
                    .animating = false,
                    .inc = 100,
                    .dec = 100,
                    .upArrowTexture = upButtonTexture,
                    .downArrowTexture = downButtonTexture,
                    .title = self.chooseFuelTitle,
                    .transform = .{
                        .x = @divFloor(self.sceneCtx.gameCtx.screenWidth, 3),
                        .y = 250,
                        .rotation = 0,
                        .scale = undefined,
                    },
                    .titleColor = Color{ .a = 255, .b = 255, .g = 255, .r = 255 },
                    .iconColor = Color{ .a = 255, .b = 255, .g = 255, .r = 255 },
                    .fontSize = 30,
                };
                if (self.chooseFuelLabel) |*chooseFuelLabel| {
                    chooseFuelLabel.centerHorizontally(self.sceneCtx.gameCtx.screenWidth);
                    chooseFuelLabel.init(self.sceneCtx.engineCtx);
                }
            }
        }

        // MapView
        self.map = MapView.MapView{
            .rendererQueue = self.sceneCtx.engineCtx.rendererQueue,
            .allocator = self.sceneCtx.gameCtx.gpaAllocator,
            .x = 0,
            .y = self.sceneCtx.gameCtx.screenHeight - @divFloor(self.sceneCtx.gameCtx.screenHeight, 2),
            .w = self.sceneCtx.gameCtx.screenWidth,
            .h = @divFloor(self.sceneCtx.gameCtx.screenHeight, 2),
            .animating = false,
        };
        try self.map.init(self.sceneCtx.engineCtx.allocators.gpa);

        // StarsBackground
        self.stars = StarObjBackground{
            .rendererQueue = self.sceneCtx.engineCtx.rendererQueue,
            .x = 0,
            .y = 0,
            .r = 1,
            .w = self.sceneCtx.gameCtx.screenWidth,
            .h = @divFloor(self.sceneCtx.gameCtx.screenHeight, 2),
            .allocator = self.sceneCtx.gameCtx.gpaAllocator,
            .stars = undefined,
            .debug = false,
        };
        try self.stars.init(self.sceneCtx.engineCtx.allocators.gpa);

        // Save Ship, Terrain, Background in ctx if not already
        self.sceneCtx.ship = &self.ship;
        self.sceneCtx.terrain = &self.map;
        self.sceneCtx.background = &self.stars;
        self.sceneCtx.shipUi = &self.shipUi;

        self.cached = true;
    }

    pub fn deinit(self: FloatingMenuScene) void {
        // const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));
        self.ship.deinit();
        self.map.deinit();
        self.stars.deinit();
    }

    fn update(ptr: *anyopaque, dt: f32) !void {
        const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));

        if (self.sceneCtx.engineCtx.inputManager.isKeyPressed(inputManager.RayKey.getKeyEnter())) {
            if (self.sceneCtx.fuel <= 0) {
                self.sceneCtx.fuel = @as(f32, @floatFromInt(self.chooseFuelLabel.?.value));
                self.ship.shipEngine.fuel = self.sceneCtx.fuel;
                // reset score
                self.sceneCtx.gameCtx.gameScores.resetTempScore();
            }

            try self.sceneCtx.engineCtx.sharedEvent.fireEvent("SCENE_CHANGE_PLAYING");
            std.debug.print("FIRED EVENT", .{});
            return;
        }

        if (self.sceneCtx.engineCtx.inputManager.isKeyPressed(inputManager.RayKey.getKeyTab())) {
            try self.sceneCtx.engineCtx.sharedEvent.fireEvent("SCENE_CHANGE_HIGH_SCORES");
            return;
        }

        self.shipUi.vs = self.ship.shipEngine.velX;
        self.shipUi.hs = self.ship.shipEngine.velY;
        self.shipUi.fuelTotal = self.ship.shipEngine.fuel;
        self.shipUi.scoreTotal = self.sceneCtx.gameCtx.gameScores.tempScore;
        try self.shipUi.refresh();

        try self.shipAnimation.update(dt);
        try self.shipUi.update(dt);
        try self.map.update(0, dt);
        try self.stars.update(dt);

        if (self.chooseFuelLabel) |*chooseFuel| {
            try chooseFuel.update(dt);
        }

        // if (self.goToHighScores) |*highScores| {
        //     try highScores.update(dt);
        // }
    }

    fn render(ptr: *anyopaque) !void {
        const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));
        try self.shipAnimation.render();
        try self.map.render();
    }

    fn renderUI(ptr: *anyopaque) !void {
        const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));
        try self.stars.render();
        try self.shipUi.render();

        if (self.chooseFuelLabel) |*fuelLabel| {
            try fuelLabel.render();
        }
        // if (self.goToHighScores) |*goToHighScores| {
        //     try goToHighScores.render();
        // }
    }

    pub const vtable = SceneVTable{
        .init = init,
        .update = update,
        .render = render,
        .renderUI = renderUI,
    };
};
