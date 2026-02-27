// ship.zig
// ship object, exposes ship struct, binds ship-engine, renders related structures of ship (gives render stuff) overall binds ship struc
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererLine = renderer.renderer.RendererLine;

const MathHelper = renderer.math.MathHelper;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const EngineContext = @import("engine").engineContext.EngineContext;
const SimplePhysics = renderer.physics;
const InputManager = renderer.inputManager.InputManager;

const ShipEngine = @import("./ship-engine.zig").ShipEngine;

pub const ShipMath = struct {
    pub fn rotate(px: f32, py: f32, cosA: f32, sinA: f32) struct { x: f32, y: f32 } {
        return .{
            .x = px * cosA - py * sinA,
            .y = px * sinA + py * cosA,
        };
    }
};

pub const ShipLeg = struct {
    pub fn draw(leg: RendererData, wx: f32, wy: f32, rotation: f32) RendererData {
        const rad = std.math.degreesToRadians(rotation);
        const cosA = std.math.cos(rad);
        const sinA = std.math.sin(rad);

        const l1p1 = ShipMath.rotate(leg.line.x1, leg.line.y1, cosA, sinA);
        const l1p2 = ShipMath.rotate(leg.line.x2, leg.line.y2, cosA, sinA);

        leg.line.x1 = wx + l1p1.x;
        leg.line.y1 = wy + l1p1.y;
        leg.line.x2 = wx + l1p2.x;
        leg.line.y2 = wy + l1p2.y;
    }
};

pub const ShipBody = struct {
    pub fn draw(body: RendererData, wx: f32, wy: f32, rotation: f32) RendererData {
        const rad = std.math.degreesToRadians(rotation);
        const cosA = std.math.cos(rad);
        const sinA = std.math.sin(rad);

        const bodyRot = ShipMath.rotate(body.circle.x, body.circle.y, cosA, sinA);

        var bodyRender = body;
        bodyRender.circle.x = wx + bodyRot.x;
        bodyRender.circle.y = wy + bodyRot.y;
        bodyRender.circle.rotation = rotation;
    }
};

pub const ShipConnector = struct {
    pub fn draw(bodyConnector: RendererData, wx: f32, wy: f32, rotation: f32) RendererData {
        const rad = std.math.degreesToRadians(rotation);
        const cosA = std.math.cos(rad);
        const sinA = std.math.sin(rad);

        const rectRot = ShipMath.rotate(bodyConnector.rectangle.x, bodyConnector.rectangle.y, cosA, sinA);

        var rectRender = bodyConnector;
        rectRender.rectangle.x = wx + rectRot.x;
        rectRender.rectangle.y = wy + rectRot.y;
        rectRender.rectangle.rotation = rotation;
    }
};

pub const Ship = struct {
    rendererQueue: *RendererQueue,

    transform: Transform,

    w: f32, // 106
    h: f32, // 200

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
        self.initCollisionPoints();
        self.shipEngine.init(self.x, self.y);
    }

    pub fn update(self: *Ship, dt: f32) void {
        self.handleKeyboard(dt);
        self.shipEngine.update(dt);
        self.syncShipAndEngine();
    }

    pub fn rotate(px: f32, py: f32, cosA: f32, sinA: f32) struct { x: f32, y: f32 } {
        return .{
            .x = px * cosA - py * sinA,
            .y = px * sinA + py * cosA,
        };
    }

    pub fn render(self: *Ship) !void {
        const rad = std.math.degreesToRadians(self.transform.rotation);
        const cosA = std.math.cos(rad);
        const sinA = std.math.sin(rad);

        const worldX = self.transform.position.x;
        const worldY = self.transform.position.y;

        // ========================
        // Body (circle)
        // ========================

        const bodyRot = rotate(self.body.circle.x, self.body.circle.y, cosA, sinA);

        var bodyRender = self.body;
        bodyRender.circle.x = worldX + bodyRot.x;
        bodyRender.circle.y = worldY + bodyRot.y;
        bodyRender.circle.rotation = self.transform.rotation;
        const bodyCmd = RendererCommand{ .zOrder = 0, .data = bodyRender };

        self.rendererQueue.push(bodyCmd);

        // ========================
        // Connector (rectangle)
        // ========================

        const rectRot = rotate(self.bodyConnector.rectangle.x, self.bodyConnector.rectangle.y, cosA, sinA);

        var rectRender = self.bodyConnector;
        rectRender.rectangle.x = worldX + rectRot.x;
        rectRender.rectangle.y = worldY + rectRot.y;
        rectRender.rectangle.rotation = self.transform.rotation;

        const rectCmd = RendererCommand{ .zOrder = 0, .data = rectRender };
        self.rendererQueue.push(rectCmd);

        // ========================
        // Leg 1 (line)
        // ========================

        const l1p1 = rotate(self.leg1.line.x1, self.leg1.line.y1, cosA, sinA);
        const l1p2 = rotate(self.leg1.line.x2, self.leg1.line.y2, cosA, sinA);

        var leg1Render = self.leg1;
        leg1Render.line.x1 = worldX + l1p1.x;
        leg1Render.line.y1 = worldY + l1p1.y;
        leg1Render.line.x2 = worldX + l1p2.x;
        leg1Render.line.y2 = worldY + l1p2.y;

        const leg1Cmd = RendererCommand{ .zOrder = 0, .data = leg1Render };
        self.rendererQueue.push(leg1Cmd);

        // ========================
        // Leg 2 (line)
        // ========================

        const l2p1 = rotate(self.leg2.line.x1, self.leg2.line.y1, cosA, sinA);
        const l2p2 = rotate(self.leg2.line.x2, self.leg2.line.y2, cosA, sinA);

        var leg2Render = self.leg2;
        leg2Render.line.x1 = worldX + l2p1.x;
        leg2Render.line.y1 = worldY + l2p1.y;
        leg2Render.line.x2 = worldX + l2p2.x;
        leg2Render.line.y2 = worldY + l2p2.y;

        const leg2Cmd = RendererCommand{ .zOrder = 0, .data = leg2Render };
        self.rendererQueue.push(leg2Cmd);
    }

    // internals
    pub fn updateCollisionPoints(self: *Ship) void {
        const rad = std.math.degreesToRadians(self.transform.rotation);
        const cosA = std.math.cos(rad);
        const sinA = std.math.sin(rad);

        for (self.colliderObject.points, 0..) |*p, i| {
            const local = self.localCollsionPoints[i];

            const rx = local.x * cosA - local.y * sinA;
            const ry = local.x * sinA + local.y * cosA;

            p.coords.x = self.transform.position.x + rx;
            p.coords.y = self.transform.position.y + ry;
        }
    }

    pub fn initCollisionPoints(self: *Ship) void {
        self.colliderObject = SimplePhysics.Coll_Shape{
            // On circle body
            .points = [_]SimplePhysics.CollPoint{
                SimplePhysics.CollPoint{ .coords = .{
                    .x = self.body.circle.x,
                    .y = self.body.circle.y + self.body.circle.r,
                } },
                SimplePhysics.CollPoint{ .coords = .{
                    .x = self.body.circle.x - self.body.circle.r,
                    .y = self.body.circle.y,
                } },
                SimplePhysics.CollPoint{ .coords = .{
                    .x = self.body.circle.x + self.body.circle.r,
                    .y = self.body.circle.y,
                } },
                // On connector rectangle (in middle bottom) NO NEED CURRENTYL
                // SimplePhysics.CollPoint{ .coords = .{
                //     .x = self.bodyConnector.rectangle.x + self.bodyConnector.rectangle.w / 2,
                //     .y = self.bodyConnector.rectangle.y + self.bodyConnector.rectangle.h,
                // } },
                // On bottom of legs
                SimplePhysics.CollPoint{ .coords = .{
                    .x = self.leg1.line.x2,
                    .y = self.leg2.line.y2,
                } },
                SimplePhysics.CollPoint{ .coords = .{
                    .x = self.leg2.line.x2,
                    .y = self.leg2.line.y2,
                } },
            },
        };
    }

    pub fn handleKeyboard(self: *Ship, dt: f32) void {
        _ = dt;
        self.inputManager.handleKeyPress(1);
        self.inputManager.handleKeyPress(2);
        self.inputManager.handleKeyPress(3);
    }

    pub fn syncShipAndEngine(self: *Ship) void {
        self.transform.position.x = self.shipEngine.x;
        self.transform.position.y = self.shipEngine.y;
        self.transform.rotation = self.shipEngine.currentRotationAngle;
    }

    pub fn initBody(self: *Ship) void {
        self.bodyRadius = self.w / 2;

        self.body = RendererData{ .circle = .{
            .x = self.x + self.w / 2,
            .y = self.y + 16,
            .r = self.w / 2,
            .color = self.color.toRl(),
            .rotation = self.rotation,
        } };
        self.bodyConnector = RendererData{ .rectangle = .{
            .color = self.color.toRl(),
            .x = self.body.circle.x - self.bodyRadius - 8,
            .y = self.body.circle.y - self.bodyRadius,
            .w = self.bodyRadius * 2 + 16,
            .h = 20,
            .rotation = self.rotation,
        } };
        self.leg1 = RendererData{ .line = .{
            .x1 = self.bodyConnector.rectangle.x + 16,
            .x2 = self.bodyConnector.rectangle.x - 16,
            .y1 = self.bodyConnector.rectangle.y + 20,
            .y2 = self.bodyConnector.rectangle.y + 80,
            .color = self.color.toRl(),
            .rotation = self.rotation,
        } };
        self.leg2 = RendererData{ .line = .{
            .x1 = self.bodyConnector.rectangle.x + self.bodyConnector.rectangle.w - 16,
            .x2 = self.bodyConnector.rectangle.x + self.bodyConnector.rectangle.w + 16,
            .y1 = self.bodyConnector.rectangle.y + 20,
            .y2 = self.bodyConnector.rectangle.y + 80,
            .color = self.color.toRl(),
            .rotation = self.rotation,
        } };
    }
};
