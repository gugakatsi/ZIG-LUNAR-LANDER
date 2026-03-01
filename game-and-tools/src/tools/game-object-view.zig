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

pub const ToolGameObjectView = struct {
    // Allocators
    gpaAllocator: std.heap.GeneralPurposeAllocator(.{}),
    levelAllocator: std.heap.ArenaAllocator = undefined,
    frameAllocator: std.heap.ArenaAllocator = undefined,
    // Screen
    windowWrapper: WindowWrapper = undefined,
    screenWidth: i32 = 800,
    screenHeight: i32 = 450,
    screenConfig: WindowConfig = undefined,
    // Engine-core-modules
    rendererQueue: RendererQueue = undefined,
    audioRenderer: AudioRenderer = undefined,
    resManager: ResManager = undefined,
    inputManager: InputManager = undefined,
    debugOpts: DebugOpts = undefined,
    // Engine-tools
    physics: SimplePhysics = undefined,
    camera: CameraWrapper = undefined,
    cameraConfig: CameraConfig = undefined,
    stateMachine: StateMachine = undefined,
    tween: Tween = undefined,
    // EngineCtx
    engineCtx: EngineCtx = undefined,

    pub fn init(self: *ToolGameObjectView) void {
        // ALLOCATOR
        self.gpa = std.heap.GeneralPurposeAllocator(.{}){};
        const gpa_alloc = self.gpa.allocator();

        self.level_arena = std.heap.ArenaAllocator.init(gpa_alloc);
        self.frame_arena = std.heap.ArenaAllocator.init(gpa_alloc);
        // SCREEN
        self.screenConfig = .{ .w = self.screenWidth, .h = self.screenHeight, .targetFps = 60, .title = "GAME OBJECT VIEW TOOL" };
        self.windowWrapper = WindowWrapper{};
        self.windowWrapper.initWindow(self.screenConfig);
        // Engine core modules
        self.debugOpts = DebugOpts{
            .collisionOverlays = true,
            .showIds = true,
        };
        self.rendererQueue = RendererQueue{};
        self.rendererQueue.init(self.gpaAllocator);
        self.audioRenderer = AudioRenderer{};
        self.resManager = ResManager{};
        self.resManager.init(self.gpaAllocator, self.debugOpts);
        self.inputManager = InputManager{};
        self.inputManager.init(self.gpaAllocator, inputManager.RaylibBackend);
        // Engine tools
        self.physics = SimplePhysics{};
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
        // Other tools
        self.stateMachine = StateMachine{};
        self.tween = Tween{};
        // Engine CTX
        self.engineCtx = EngineCtx{ .allocators = EngineAllocators{ .gpa = self.gpaAllocator, .frame_arena = self.frameAllocator, .level_arena = self.levelAllocator }, .audio = &self.audioRenderer, .inputManager = &self.inputManager, .rendererQueue = &self.rendererQueue, .resManager = &self.resManager, .window = &self.windowWrapper, .debugOpts = &self.debugOpts, .guiRenderer = undefined, .sharedEvent = undefined, .uiQueue = undefined, .renderer = undefined };
    }

    pub fn loop(self: ToolGameObjectView) void {}

    pub fn deinit(self: *ToolGameObjectView) void {
        self.rendererQueue.deinit();
        self.resManager.deinit();
        self.inputManager.deinit();

        self.level_arena.deinit();
        self.frame_arena.deinit();

        _ = self.gpa.deinit();

        WindowWrapper.close();
    }
};
