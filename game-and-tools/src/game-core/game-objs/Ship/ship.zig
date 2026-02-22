// ship.zig
// ship object, exposes ship struct, binds ship-engine, renders related structures of ship (gives render stuff) overall binds ship struct
const renderer = @import("engine");
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererLine = renderer.renderer.RendererLine;

const MathHelper = renderer.math.MathHelper;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const EngineContext = @import("engine").engineContext.EngineContext;
const SimplePhysics = renderer.physics;
const InputManager = renderer.inputManager.InputManager;

const ShipEngine = @import("./ship-engine.zig").ShipEngine;

pub const Ship = struct {
    x: f32,
    y: f32,
    w: f32, // 106
    h: f32, // 200
    rotation: f32,

    colliderObject: SimplePhysics.Coll_Shape_Points, // from engine
    shipEngine: ShipEngine,

    color: Color,
    body: RendererData,
    bodyRadius: f32,
    bodyConnector: RendererData,
    leg1: RendererData,
    leg2: RendererData,

    inputManager: *InputManager,

    pub fn init(self: *Ship) void {
        self.initBody();
        self.shipEngine.init(self.x, self.y);
    }

    pub fn update(self: *Ship, dt: f32) void {
        self.handleKeyboard(dt);
        self.shipEngine.update(dt);
        self.syncShipAndEngine();
    }

    pub fn render(self: *Ship, dt: f32) void {
        // Put each part of the body in render buffer
        _ = self;
        _ = dt;
    }

    // internals
    pub fn initCollisionPoints(self: *Ship) void {
        _ = self;
    }

    pub fn handleKeyboard(self: *Ship, dt: f32) void {
        // thurst
        if (self.inputManager.isKeyPressed(1)) {
            self.shipEngine.thrust(dt);
        }

        // rotation
        if (self.inputManager.isKeyPressed(2)) {
            self.shipEngine.rotate(1, dt);
        } else if (self.inputManager.isKeyPressed(3)) {
            self.shipEngine.rotate(-1, dt);
        }
    }

    pub fn syncShipAndEngine(self: *Ship) void {
        self.rotation = self.shipEngine.currentRotationAngle;
        self.x = self.shipEngine.x;
        self.y = self.shipEngine.y;
    }

    pub fn initBody(self: *Ship) void {
        self.bodyRadius = self.w / 2;

        self.body = RendererData{ .circle = .{
            .x = self.x + self.w / 2,
            .y = self.y + 16,
            .r = self.w / 2,
            .color = self.color.toRl(),
        } };
        self.bodyConnector = RendererData{ .rectangle = .{
            .color = self.color.toRl(),
            .x = self.body.circle.x - self.bodyRadius - 8,
            .y = self.body.circle.y - self.bodyRadius,
            .w = self.bodyRadius * 2 + 16,
            .h = 20,
        } };
        self.leg1 = RendererData{ .line = .{
            .x1 = self.bodyConnector.rectangle.x + 16,
            .x2 = self.bodyConnector.rectangle.x - 16,
            .y1 = self.bodyConnector.rectangle.y + 20,
            .y2 = self.bodyConnector.rectangle.y + 80,
            .color = self.color.toRl(),
        } };
        self.leg2 = RendererData{ .line = .{
            .x1 = self.bodyConnector.rectangle.x + self.bodyConnector.rectangle.w - 16,
            .x2 = self.bodyConnector.rectangle.x + self.bodyConnector.rectangle.w + 16,
            .y1 = self.bodyConnector.rectangle.y + 20,
            .y2 = self.bodyConnector.rectangle.y + 80,
            .color = self.color.toRl(),
        } };
    }
};
