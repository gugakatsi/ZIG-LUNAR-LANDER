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

pub const ToolGameObjectView = struct {
    // Allocators
    gpa: std.heap.DebugAllocator(.{}) = undefined,
    gpaAllocator: std.mem.Allocator = undefined,
    levelAllocator: std.heap.ArenaAllocator = undefined,
    frameAllocator: std.heap.ArenaAllocator = undefined,
    // Screen
    windowWrapper: WindowWrapper = undefined,
    screenWidth: i32 = 1500,
    screenHeight: i32 = 1200,
    screenConfig: WindowConfig = undefined,
    // Engine-core-modules
    rendererQueue: RendererQueue = undefined,
    audioRenderer: AudioRenderer = undefined,
    resManager: ResManager = undefined,
    inputManager: InputManager = undefined,
    debugOpts: DebugOpts = undefined,
    // Engine-tools
    physics: SimplePhysics.SimplePhysics = undefined,
    camera: CameraWrapper = undefined,
    cameraConfig: CameraConfig = undefined,
    stateMachine: StateMachine = undefined,
    tween: Tween = undefined,
    // EngineCtx
    engineCtx: EngineCtx = undefined,

    // startObj
    starObj: StarObj = undefined,
    starObjBackground: StarObjBackground = undefined,
    // in-game-gui
    testLabel: [:0]const u8 = undefined,
    testFontPath: [:0]const u8 = undefined,
    testFont: ?resManager.Font = undefined,
    dimmingLabel: DimmingLabel = undefined,
    inGameIcon: InGameIcon.InGameIcon = undefined,
    inGameIconLabel: IconLabel.InGameIconLabel = undefined,
    chooseNumberLabel: ChooseNumberLabel = undefined,
    shipUi: ShipUi.ShipUi = undefined,
    // images
    downButtonImage: [:0]const u8 = undefined,
    upButtonImage: [:0]const u8 = undefined,
    tabButtonImage: [:0]const u8 = undefined,
    downButtonTexture: ?resManager.Texture = undefined,
    tabButtonTexture: ?resManager.Texture = undefined,
    upButtonTexture: ?resManager.Texture = undefined,
    // debug menus
    gameDebugMenu: GameDebugMenu.GameDebugMenu = undefined,
    engineDebugMenu: EngineDebugMenu.EngineDebugMenu = undefined,
    // mapview
    mapView: MapView.MapView = undefined,
    // ship
    ship: Ship.Ship = undefined,
    shipEngine: ShipEngine.ShipEngine = undefined,
    floatingShip: FloatingShip.FloatingShipAnim = undefined,
    crashingShip: CrashingShip.CrashShipAnim = undefined,

    pub fn init(self: *ToolGameObjectView) !void {
        // ALLOCATOR
        self.gpa = std.heap.GeneralPurposeAllocator(.{}){};
        self.gpaAllocator = self.gpa.allocator();

        self.levelAllocator = std.heap.ArenaAllocator.init(self.gpaAllocator);
        self.frameAllocator = std.heap.ArenaAllocator.init(self.gpaAllocator);
        // SCREEN
        self.screenConfig = .{ .w = self.screenWidth, .h = self.screenHeight, .targetFps = 60, .title = "GAME OBJECT VIEW TOOL" };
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
        self.resManager = ResManager{
            .debugOpts = undefined,
        };
        self.resManager.init(self.gpaAllocator, self.debugOpts);
        self.inputManager = InputManager{};
        self.inputManager.init(self.gpaAllocator, inputManager.RaylibBackend);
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
        // Other tools
        self.stateMachine = StateMachine{
            .current = undefined,
        };
        // self.tween = Tween{};
        // Engine CTX
        self.engineCtx = EngineCtx{ .allocators = EngineAllocators{ .gpa = self.gpaAllocator, .frame_arena = &self.frameAllocator, .level_arena = &self.levelAllocator }, .audio = &self.audioRenderer, .inputManager = &self.inputManager, .rendererQueue = &self.rendererQueue, .resManager = &self.resManager, .window = &self.windowWrapper, .debugOpts = self.debugOpts, .guiRenderer = undefined, .sharedEvent = undefined, .uiQueue = undefined, .renderer = undefined };

        // StarObj
        self.starObj = StarObj{
            .x = 132,
            .y = 132,
            .r = 1,
            .rendererQueue = &self.rendererQueue,
            .debug = false,
        };
        // TODO distnghs between mem.alloc and mem.AreanaAlloc etc...
        self.starObjBackground = StarObjBackground{
            .rendererQueue = &self.rendererQueue,
            .x = 0,
            .y = 0,
            .r = 1,
            .w = self.screenWidth,
            .h = @divFloor(self.screenHeight, 2),
            .allocator = self.gpaAllocator,
            .stars = undefined,
            .debug = false,
        };
        try self.starObjBackground.init(self.gpaAllocator);
        //
        self.testLabel = try CHelper.toCString(self.gpaAllocator, "1000");
        self.dimmingLabel = DimmingLabel{
            .rendererQueue = &self.rendererQueue,
            .text = self.testLabel,
            .fontSize = 16.0,
            .x = 16,
            .y = 16,
            .w = 100,
            .h = 20,
            .debug = false,
            .animating = true,
        };
        // StarObj Background
        std.debug.print("REACHED EN OF INIT", .{});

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

        // Fonts
        self.testFontPath = try CHelper.toCString(self.gpaAllocator, "assets/fonts/BenderLight.ttf");
        try self.resManager.loadFontAs(self.testFontPath, 99);
        self.testFont = self.resManager.getFont(99);

        // InGameIcon
        if (self.tabButtonTexture) |tabTexture| {
            std.debug.print("TEXTURE {any}", .{tabTexture});
            self.inGameIcon = InGameIcon.InGameIcon{ .rendererQueue = &self.rendererQueue, .color = Color{
                .a = 255,
                .b = 255,
                .g = 255,
                .r = 255,
            }, .h = 32, .w = 32, .texture = tabTexture, .transform = .{
                .rotation = 0,
                .x = 100,
                .y = 100,
                .scale = undefined,
            } };
        }
        // InGameIconLabel
        if (self.tabButtonTexture) |tabTexture| {
            self.inGameIconLabel = IconLabel.InGameIconLabel{
                .fontSize = 30,
                .rendererQueue = &self.rendererQueue,
                .transform = .{
                    .x = 400,
                    .y = 400,
                    .rotation = 0,
                    .scale = undefined,
                },
                .h = 50,
                .w = 50,
                .title = self.testLabel,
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
            self.inGameIconLabel.init();
        }
        // ChooseNumberLabel
        if (self.upButtonTexture) |upButtonText| {
            if (self.downButtonTexture) |downButtonText| {
                self.chooseNumberLabel = ChooseNumberLabel{
                    .rendererQueue = &self.rendererQueue,
                    .font = self.testFont,
                    .engineCtx = &self.engineCtx,
                    .value = 1000,
                    .w = 0,
                    .h = 0,
                    .animating = false,
                    .inc = 100,
                    .dec = 100,
                    .upArrowTexture = upButtonText,
                    .downArrowTexture = downButtonText,
                    .title = CHelper.rlFormatStrInt(1000),
                    .transform = .{
                        .x = 300,
                        .y = 300,
                        .rotation = 0,
                        .scale = undefined,
                    },
                    .titleColor = Color{ .a = 255, .b = 255, .g = 255, .r = 255 },
                    .iconColor = Color{ .a = 255, .b = 255, .g = 255, .r = 255 },
                    .fontSize = 30,
                };
                self.chooseNumberLabel.init(&self.engineCtx);
            }
        }

        // ShipUI
        self.shipUi = ShipUi.ShipUi{
            .rendererQueue = &self.rendererQueue,
            .allocator = self.gpaAllocator,
            .x = 32,
            .y = 132,
            .x1 = self.screenWidth - 140,
            .y2 = 132,
            .font = self.testFont,
        };
        try self.shipUi.init(self.gpaAllocator);

        // Game-map basic
        // TODO y thing issue maxHeight?
        self.mapView = MapView.MapView{
            .rendererQueue = &self.rendererQueue,
            .allocator = self.gpaAllocator,
            .x = 0,
            .y = 250,
            .w = self.screenWidth,
            .h = self.screenHeight - 250,
            .animating = false,
        };
        try self.mapView.init(self.gpaAllocator);
        // try self.mapView.update(1199, 33.0);
        // Ship
        self.ship = Ship.Ship{
            .w = 45,
            .h = 45,
            .inputManager = &self.inputManager,
            .rendererQueue = &self.rendererQueue,
            .bodyRadius = 35,
            .transform = .{
                .xv = 150,
                .yv = 150,
                .rotationV = -45,
                .scale = undefined,
            },
        };
        try self.ship.init(self.gpaAllocator);
        // FloatShipAnim
        // self.floatingShip = FloatingShip.FloatingShipAnim{
        //     .ship = &self.ship,
        // };
        // self.floatingShip.init(100, 100);
        // CrashShipAnim
        // self.crashingShip = CrashingShip.CrashShipAnim{ .rendererQueue = &self.rendererQueue, .ship = &self.ship };
        // try self.crashingShip.init();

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
        self.engineDebugMenu.init();
    }

    pub fn loop(self: *ToolGameObjectView) !void {
        std.debug.print("REACHED LOOP", .{});
        while (!WindowWrapper.windowShouldClose()) {
            // inputs
            // std.debug.print("REACHED INSIDE LOOP", .{});
            // update
            // TOOD manually update gameDebugMenu
            self.gameDebugMenu.fps = @as(f32, @floatFromInt(self.windowWrapper.getFps()));
            self.gameDebugMenu.velX = self.ship.shipEngine.velX;
            self.gameDebugMenu.velY = self.ship.shipEngine.velY;
            self.gameDebugMenu.refresh();

            //
            const dt = self.windowWrapper.getFrameTime();
            // std.debug.print("DT {any}", .{dt});
            self.starObj.update(dt);
            try self.starObjBackground.update(dt);
            self.dimmingLabel.update(dt);
            try self.inGameIcon.update(dt);
            try self.inGameIconLabel.update(dt);
            try self.chooseNumberLabel.update(dt);
            try self.shipUi.update(dt);
            try self.physics.applyGravity(&self.ship.shipEngine.velY, dt);
            // self.crashingShip.update(dt);
            try self.ship.update(dt);
            try self.mapView.update(@as(i32, @intFromFloat(self.camera.camera.target.x)), dt);
            // draw
            DrawManager.beginFrame();
            defer DrawManager.endFrame();
            DrawManager.clearBackground();
            // std.debug.print("REACHED BEFORE DRAW SCOPE", .{});
            {
                self.camera.begin();
                // self.camera.follow((self.ship.transform.xv - @as(f32, @floatFromInt(self.screenWidth)) / 4), 0);
                const target = self.ship.transform.xv - @as(f32, @floatFromInt(self.screenWidth)) * 0.25;
                if (target > self.camera.camera.target.x) {
                    self.camera.camera.target.x = target;
                } else if (target < self.camera.camera.target.x) {
                    self.camera.camera.target.x = target;
                }

                defer self.camera.end();
                // Render queue
                // std.debug.print("REACHED BEFORE INSIDE SCOPE", .{});
                // try self.starObj.render();
                try self.starObjBackground.render();
                try self.dimmingLabel.render();
                try self.inGameIcon.render();
                // try self.inGameIconLabel.render();
                try self.chooseNumberLabel.render();
                try self.shipUi.render();
                try self.mapView.render();
                // try self.floatingShip.render();
                try self.gameDebugMenu.render();
                try self.engineDebugMenu.render();
                try self.ship.render();
                // Rendering
                // std.debug.print("REACHED BEFORE FLUSH SCOPE", .{});
                try self.flushRenderQueue();
            }
        }
    }

    pub fn flushRenderQueue(self: *ToolGameObjectView) !void {
        for (self.rendererQueue.queue.items) |cmd| {
            try Renderer.render(&cmd.data, false);
        }

        self.rendererQueue.queue.clearRetainingCapacity();
    }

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
