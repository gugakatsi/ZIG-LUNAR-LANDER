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

//GameEventsProcessor
const gameEventsProcessor = game_core.GameEventsProcessor;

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

// FrameRecorder
const FrameRecorder = game_core.ReplayRecord.SceneFrameRingBuffer;

// GameManager
const GameManager = @import("./game-manager.zig").GameManager;
const GameStates = @import("./scene-states.zig");

pub const GameContext = struct {
    // Allocators
    gpa: std.heap.DebugAllocator(.{}) = undefined,
    gpaAllocator: std.mem.Allocator = undefined,
    levelAllocator: std.heap.ArenaAllocator = undefined,
    frameAllocator: std.heap.ArenaAllocator = undefined,

    // Screen
    windowWrapper: WindowWrapper = undefined,
    screenWidth: i32 = 2560,
    screenHeight: i32 = 1200,
    screenConfig: WindowConfig = undefined,

    // Engine-core-modules
    rendererQueue: RendererQueue = undefined,
    audioRenderer: AudioRenderer = undefined,
    resManager: ResManager = undefined,
    inputManager: InputManager = undefined,
    debugOpts: DebugOpts = undefined,
    sharedEvent: engine.sharedEvent.SharedEvent = undefined,

    // SceneManger
    sceneManager: SceneManager.SceneManager = undefined,

    // Engine-tools
    physics: SimplePhysics.SimplePhysics = undefined,
    camera: CameraWrapper = undefined,
    cameraConfig: CameraConfig = undefined,
    stateMachine: StateMachine = undefined,

    // EngineCtx
    engineCtx: EngineCtx = undefined,

    // images
    downButtonImage: [:0]const u8 = undefined,
    upButtonImage: [:0]const u8 = undefined,
    tabButtonImage: [:0]const u8 = undefined,
    downButtonTexture: ?resManager.Texture = undefined,
    tabButtonTexture: ?resManager.Texture = undefined,
    upButtonTexture: ?resManager.Texture = undefined,
    // sound
    thurstSound: ?resManager.Sound = null,
    thurstSoundPath: [:0]const u8 = undefined,
    explosionSound: ?resManager.Sound = null,
    explosionSoundPath: [:0]const u8 = undefined,

    // gameEvsProcessor
    gameEventsProcessor: gameEventsProcessor.GameEventsProcessor = undefined,
    // Scores and rules
    gameRulesChecker: game_core.GameRules.GameRulesChecker = undefined,
    gameScores: game_core.GameScores.GameScores = undefined,

    // font
    fontPath: [:0]const u8 = undefined,
    spaceFont: ?resManager.Font = undefined,

    // debug menus
    gameDebugMenu: GameDebugMenu.GameDebugMenu = undefined,
    engineDebugMenu: EngineDebugMenu.EngineDebugMenu = undefined,

    // frame recorder
    frameRecorder: FrameRecorder = undefined,

    // gameManager
    gameManager: GameManager = undefined,

    pub fn init(self: *GameContext) !void {
        // ALLOCATOR
        self.gpa = std.heap.GeneralPurposeAllocator(.{}){};
        self.gpaAllocator = self.gpa.allocator();

        self.levelAllocator = std.heap.ArenaAllocator.init(self.gpaAllocator);
        self.frameAllocator = std.heap.ArenaAllocator.init(self.gpaAllocator);
        // SCREEN
        self.screenConfig = .{ .w = self.screenWidth, .h = self.screenHeight, .targetFps = 60, .title = "ZIG LUNAR LANDER" };
        self.windowWrapper = WindowWrapper{};
        self.windowWrapper.initWindow(self.screenConfig);
        // Engine core modules
        self.debugOpts = DebugOpts{
            .collisionOverlays = true,
            // .showIds = true,
        };
        self.rendererQueue = RendererQueue{};
        self.rendererQueue.init(self.gpaAllocator);
        self.audioRenderer = AudioRenderer{};
        self.audioRenderer.init();
        self.resManager = ResManager{
            .debugOpts = undefined,
        };
        self.resManager.init(self.gpaAllocator, self.debugOpts);
        self.inputManager = InputManager{};
        self.inputManager.init(self.gpaAllocator, inputManager.RaylibBackend);

        // SharedEvent
        self.sharedEvent = engine.sharedEvent.SharedEvent{
            .allocator = self.gpaAllocator,
        };
        self.sharedEvent.init(self.gpaAllocator);

        // SceneManager
        self.sceneManager = SceneManager.SceneManager{};

        // FrameRecorder
        self.frameRecorder = FrameRecorder{
            .allocator = self.gpaAllocator,
        };
        self.frameRecorder.init();

        // Engine tools
        self.physics = SimplePhysics.SimplePhysics{};

        // Camera
        self.cameraConfig = CameraConfig{
            .offsetX = 0,
            .offsetY = 0,
            .targetX = 0,
            .targetY = 0,
            .rotation = 0,
            .zoom = 1,
        };
        self.camera = CameraWrapper{};
        self.camera.init(self.cameraConfig);

        // self.tween = Tween{};
        // Engine CTX
        self.engineCtx = EngineCtx{ .allocators = EngineAllocators{ .gpa = self.gpaAllocator, .frame_arena = undefined, .level_arena = undefined }, .audio = &self.audioRenderer, .inputManager = &self.inputManager, .rendererQueue = &self.rendererQueue, .resManager = &self.resManager, .window = &self.windowWrapper, .debugOpts = self.debugOpts, .guiRenderer = undefined, .sharedEvent = &self.sharedEvent, .uiQueue = undefined, .renderer = undefined };

        // GameEventsProcessor
        self.gameEventsProcessor = try gameEventsProcessor.GameEventsProcessor.init(&self.engineCtx, self.gpaAllocator, self.debugOpts);
        // Game rules checker and GameScores
        self.gameRulesChecker = game_core.GameRules.GameRulesChecker{
            .engineCtx = &self.engineCtx,
        };
        self.gameScores = game_core.GameScores.GameScores{};
        self.gameScores.init(self.gpaAllocator);

        // load assets
        self.downButtonImage = try CHelper.toCString(self.gpaAllocator, "assets/images/down-arrow-white.png");
        self.upButtonImage = try CHelper.toCString(self.gpaAllocator, "assets/images/up-arrow-white.png");
        self.tabButtonImage = try CHelper.toCString(self.gpaAllocator, "assets/images/tab-white.png");
        try self.resManager.loadImagefileAs(self.downButtonImage, @intFromEnum(InGameIcon.InGameIconsList.DOWN_ARROW_BUTTON));
        try self.resManager.loadImagefileAs(self.upButtonImage, @intFromEnum(InGameIcon.InGameIconsList.UP_ARROW_BUTTON));
        try self.resManager.loadImagefileAs(self.tabButtonImage, @intFromEnum(InGameIcon.InGameIconsList.KEYBOARD_TAB_BUTTON));
        try self.resManager.loadTextureAs(self.downButtonImage, @intFromEnum(InGameIcon.InGameIconsList.DOWN_ARROW_BUTTON));
        try self.resManager.loadTextureAs(self.upButtonImage, @intFromEnum(InGameIcon.InGameIconsList.UP_ARROW_BUTTON));
        try self.resManager.loadTextureAs(self.tabButtonImage, @intFromEnum(InGameIcon.InGameIconsList.KEYBOARD_TAB_BUTTON));
        self.downButtonTexture = self.resManager.getTexture(@intFromEnum(InGameIcon.InGameIconsList.DOWN_ARROW_BUTTON));
        self.upButtonTexture = self.resManager.getTexture(@intFromEnum(InGameIcon.InGameIconsList.UP_ARROW_BUTTON));
        self.tabButtonTexture = self.resManager.getTexture(@intFromEnum(InGameIcon.InGameIconsList.KEYBOARD_TAB_BUTTON));
        // Sound
        self.thurstSoundPath = try CHelper.toCString(self.gpaAllocator, "assets/sounds/thurst.mp3");
        try self.resManager.loadSoundFileAs(self.thurstSoundPath, 777);
        self.thurstSound = self.resManager.getSound(777);

        self.explosionSoundPath = try CHelper.toCString(self.gpaAllocator, "assets/sounds/explosion.wav");
        try self.resManager.loadSoundFileAs(self.explosionSoundPath, 999);
        self.explosionSound = self.resManager.getSound(999);

        // Fonts
        self.fontPath = try CHelper.toCString(self.gpaAllocator, "assets/fonts/BenderLight.ttf");
        try self.resManager.loadFontAs(self.fontPath, 99);
        self.spaceFont = self.resManager.getFont(99);

        // Debug menus
        self.gameDebugMenu = GameDebugMenu.GameDebugMenu{
            .rendererQueue = &self.rendererQueue,
            .x = 50,
            .y = 300,
        };
        self.gameDebugMenu.init();
        self.engineDebugMenu = EngineDebugMenu.EngineDebugMenu{
            .rendererQueue = &self.rendererQueue,
            .x = self.screenWidth - 250,
            .y = 300,
        };

        // enable audio
        self.engineDebugMenu.init();

        std.debug.print("\n FULL W {any} \n", .{WindowWrapper.getFullScreenW()});
        std.debug.print("\n FULL W {any} \n", .{WindowWrapper.getFullScreenW()});
    }

    pub fn deinit(self: *GameContext) void {
        self.rendererQueue.deinit();
        self.resManager.deinit();
        self.inputManager.deinit();
        self.audioRenderer.deinit();

        self.level_arena.deinit();
        self.frame_arena.deinit();

        _ = self.gpa.deinit();

        WindowWrapper.close();
    }
};
