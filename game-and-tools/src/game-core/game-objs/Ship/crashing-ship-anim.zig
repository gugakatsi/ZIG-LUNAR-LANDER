// crash-ship-anim.zig
const std = @import("std");
const renderer = @import("engine");

const RendererData = renderer.renderer.RendererData;
const RendererCircle = renderer.renderer.RendererCircle;
const RendererLine = renderer.renderer.RendererLine;
const RendererRect = renderer.renderer.RendererRectangle;

const MathHelper = renderer.math.MathHelper;
const Vec2 = renderer.math.Vec2;
const Color = renderer.color.Color;

const rendererQueue = renderer.rendererQueue;
const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const EngineContext = @import("engine").engineContext.EngineContext;

const ship = @import("./ship.zig");
const Ship = ship.Ship;

pub const CrashTransform = struct {
    velX: f32 = 0,
    velY: f32 = 0,
    rotation: f32 = 0,

    x: f32 = 0,
    y: f32 = 0,

    x1: f32 = 0,
    y1: f32 = 0,
    x2: f32 = 0,
    y2: f32 = 0,
};

pub const CrashShipAnim = struct {
    rendererQueue: *RendererQueue,

    ship: *Ship,

    bodyCrash: CrashTransform = .{},
    leg1Crash: CrashTransform = .{},
    leg2Crash: CrashTransform = .{},
    connectorCrash: CrashTransform = .{},

    gravity: f32 = 1.0,

    pub fn init(self: *CrashShipAnim) !void {
        self.calcInitialPositions();
        try self.setOppositeVectorsAndRotations();
    }

    fn rotatePoint(x: f32, y: f32, rot: f32) Vec2 {
        const c = std.math.cos(rot);
        const s = std.math.sin(rot);

        return .{
            .x = x * c - y * s,
            .y = x * s + y * c,
        };
    }

    pub fn calcInitialPositions(self: *CrashShipAnim) void {
        const shipTransform = self.ship.transform;

        const sx = shipTransform.xv;
        const sy = shipTransform.yv;
        const rot = shipTransform.rotationV;

        // BODY
        self.bodyCrash.x = sx;
        self.bodyCrash.y = sy;
        self.bodyCrash.rotation = rot;

        // LEG1
        const l1 = self.ship.leg1;

        var p1 = rotatePoint(l1.xv1, l1.yv1, rot);
        var p2 = rotatePoint(l1.xv2, l1.yv2, rot);

        self.leg1Crash.x1 = sx + p1.x;
        self.leg1Crash.y1 = sy + p1.y;
        self.leg1Crash.x2 = sx + p2.x;
        self.leg1Crash.y2 = sy + p2.y;

        // LEG2
        const l2 = self.ship.leg2;

        p1 = rotatePoint(l2.xv1, l2.yv1, rot);
        p2 = rotatePoint(l2.xv2, l2.yv2, rot);

        self.leg2Crash.x1 = sx + p1.x;
        self.leg2Crash.y1 = sy + p1.y;
        self.leg2Crash.x2 = sx + p2.x;
        self.leg2Crash.y2 = sy + p2.y;

        // CONNECTOR
        const c = self.ship.bodyConnector;

        p1 = rotatePoint(c.xv, c.yv, rot);

        self.connectorCrash.x = sx + p1.x;
        self.connectorCrash.y = sy + p1.y;
    }

    pub fn randomSpread(r: anytype) Vec2 {
        return .{
            .x = r.float(f32) * 120 - 60,
            .y = r.float(f32) * 120 - 60,
        };
    }

    pub fn setOppositeVectorsAndRotations(self: *CrashShipAnim) !void {
        var rng: std.Random.DefaultPrng = .init(blk: {
            var seed: u64 = undefined;
            try std.posix.getrandom(std.mem.asBytes(&seed));
            break :blk seed;
        });
        const r = rng.random();

        const baseX: f32 = -self.ship.shipEngine.velX;
        const baseY: f32 = -self.ship.shipEngine.velY;

        const spread1 = randomSpread(r);
        const spread2 = randomSpread(r);
        const spread3 = randomSpread(r);
        const spread4 = randomSpread(r);

        self.bodyCrash.velX = baseX + spread1.x;
        self.bodyCrash.velY = baseY + spread1.y;

        self.leg1Crash.velX = baseX + spread2.x;
        self.leg1Crash.velY = baseY + spread2.y;

        self.leg2Crash.velX = baseX + spread3.x;
        self.leg2Crash.velY = baseY + spread3.y;

        self.connectorCrash.velX = baseX + spread4.x;
        self.connectorCrash.velY = baseY + spread4.y;
    }

    fn updatePart(part: *CrashTransform, gravity: f32, dt: f32) void {
        part.x += part.velX * dt;
        part.y += part.velY * dt;

        part.x1 += part.velX * dt;
        part.y1 += part.velY * dt;
        part.x2 += part.velX * dt;
        part.y2 += part.velY * dt;

        part.velY += gravity * dt;
    }

    pub fn update(self: *CrashShipAnim, dt: f32) void {
        updatePart(&self.bodyCrash, self.gravity, dt);
        updatePart(&self.leg1Crash, self.gravity, dt);
        updatePart(&self.leg2Crash, self.gravity, dt);
        updatePart(&self.connectorCrash, self.gravity, dt);
    }

    pub fn render(self: *CrashShipAnim) !void {
        // body
        const body = RendererCircle{
            .type = renderer.renderer.CircleType.VECTOR,
            .xv = self.bodyCrash.x,
            .yv = self.bodyCrash.y,
            .color = self.ship.color.toRl(),
            .rv = self.ship.body.rv,
            .rotationV = self.bodyCrash.rotation,
        };
        const bodyCmd = RendererCommand{ .zOrder = 0, .data = RendererData{ .circle = body } };
        try self.rendererQueue.push(bodyCmd);

        // leg1
        const leg1 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = self.leg1Crash.x1,
            .yv1 = self.leg1Crash.y1,
            .xv2 = self.leg1Crash.x2,
            .yv2 = self.leg1Crash.y2,
            .rotationV = self.leg1Crash.rotation,
            .color = self.ship.color.toRl(),
        };
        const leg1Cmd = RendererCommand{ .zOrder = 0, .data = RendererData{ .line = leg1 } };
        try self.rendererQueue.push(leg1Cmd);

        // leg2
        const leg2 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = self.leg2Crash.x1,
            .yv1 = self.leg2Crash.y1,
            .xv2 = self.leg2Crash.x2,
            .yv2 = self.leg2Crash.y2,
            .rotationV = self.leg2Crash.rotation,
            .color = self.ship.color.toRl(),
        };
        const leg2Cmd = RendererCommand{ .zOrder = 0, .data = RendererData{ .line = leg2 } };
        try self.rendererQueue.push(leg2Cmd);

        // connector
        const connector = RendererRect{
            .type = renderer.renderer.RectType.VECTOR,
            .xv = self.connectorCrash.x,
            .yv = self.connectorCrash.y,
            .rotationV = self.connectorCrash.rotation,
            .color = self.ship.color.toRl(),
        };
        const connectorCmd = RendererCommand{ .zOrder = 0, .data = RendererData{ .rectangle = connector } };
        try self.rendererQueue.push(connectorCmd);
    }
};
