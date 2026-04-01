// ship.zig
// ship object, exposes ship struct, binds ship-engine, renders related structures of ship (gives render stuff) overall binds ship struc
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RenderRect = renderer.renderer.RendererRectangle;
const RendererCircle = renderer.renderer.RendererCircle;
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
const InputHelper = renderer.inputManager.RayKey;

const ResManager = renderer.resManager;

const ShipEngine = @import("./ship-engine.zig").ShipEngine;

pub const ShipMath = struct {
    pub fn rotate(px: f32, py: f32, cosA: f32, sinA: f32) struct { x: f32, y: f32 } {
        return .{
            .x = px * cosA - py * sinA,
            .y = px * sinA + py * cosA,
        };
    }
};

// TODO: 1. Thurst animation 2. Size 3. Camera follow compatibility
pub const Ship = struct {
    debug: bool = true,

    allocator: std.mem.Allocator = undefined,
    rendererQueue: *RendererQueue,
    engineCtx: ?*EngineContext = null,

    transform: Transform,

    w: f32, // 106
    h: f32, // 200

    colliderObject: SimplePhysics.Coll_Shape_Points = undefined, // from engine
    shipEngine: ShipEngine = ShipEngine{},

    color: Color = Color{ .r = 255, .g = 255, .b = 255, .a = 255 },
    body: RendererCircle = undefined,
    bodyRadius: f32 = 0.0,
    bodyConnector: RenderRect = undefined,
    leg1: RendererLine = undefined,
    leg2: RendererLine = undefined,

    // Animation and audio
    thurstLine1: RendererLine = undefined,
    thurstLine2: RendererLine = undefined,
    thurstColor: Color = Color{
        .r = 255,
        .g = 255,
        .b = 255,
        .a = 0,
    },
    // audio
    thrustPlaying: bool = false,
    thrustLooping: bool = false,
    thurstSound: ?ResManager.Sound = null,

    // input
    inputManager: *InputManager,

    pub fn init(self: *Ship, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;

        self.initBody();
        try self.initCollisionPoints();
        self.shipEngine.init(self.transform.xv, self.transform.yv);
        self.shipEngine.currentRotationAngle = self.transform.rotationV;

        std.debug.print("ROTATION OF SHIP {any}", .{self.transform.rotationV});
    }

    pub fn deinit(self: *Ship) void {
        self.colliderObject.deinit();
    }

    pub fn update(self: *Ship, dt: f32) !void {
        try self.handleKeyboard(dt);
        self.shipEngine.update(dt);
        self.syncShipAndEngine();
        self.updateCollisionPoints();
        try self.handleSounds(dt);
    }

    pub fn rotate(px: f32, py: f32, cosA: f32, sinA: f32) struct { x: f32, y: f32 } {
        return .{
            .x = px * cosA - py * sinA,
            .y = px * sinA + py * cosA,
        };
    }

    pub fn render(self: *Ship) !void {
        const worldX = self.transform.xv;
        const worldY = self.transform.yv;
        const rotationV = self.transform.rotationV;

        const rad: f32 = std.math.degreesToRadians(rotationV);
        const cosA = std.math.cos(rad);
        const sinA = std.math.sin(rad);

        // ========================
        // Body (circle)
        // ========================

        const bodyRot = rotate(self.body.xv, self.body.yv, cosA, sinA);
        const body = RendererCircle{
            .type = renderer.renderer.CircleType.VECTOR,
            .xv = worldX + bodyRot.x,
            .yv = worldY + bodyRot.y,
            .rotationV = rotationV,
            .color = self.color.toRl(),
            .rv = self.body.rv,
        };
        const bodyCmd = RendererCommand{ .zOrder = 0, .data = RendererData{
            .circle = body,
        } };
        try self.rendererQueue.push(bodyCmd);

        // ========================
        // Connector (rectangle)
        // ========================

        const rectRot = rotate(self.bodyConnector.xv, self.bodyConnector.yv, cosA, sinA);

        const bodyConnector = RenderRect{
            .type = renderer.renderer.RectType.VECTOR,
            .xv = worldX + rectRot.x,
            .yv = worldY + rectRot.y,
            .color = self.color.toRl(),
            .rotationV = rotationV,
            .wv = self.bodyConnector.wv,
            .hv = self.bodyConnector.hv,
        };

        const rectCmd = RendererCommand{ .zOrder = 0, .data = RendererData{
            .rectangle = bodyConnector,
        } };
        try self.rendererQueue.push(rectCmd);

        // ========================
        // Leg 1 (line)
        // ========================

        const l1p1 = rotate(self.leg1.xv1, self.leg1.yv1, cosA, sinA);
        const l1p2 = rotate(self.leg1.xv2, self.leg1.yv2, cosA, sinA);

        const leg1 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = worldX + l1p1.x,
            .yv1 = worldY + l1p1.y,
            .xv2 = worldX + l1p2.x,
            .yv2 = worldY + l1p2.y,
            .color = self.color.toRl(),
            .rotationV = rotationV,
        };

        const leg1Cmd = RendererCommand{ .zOrder = 0, .data = RendererData{
            .line = leg1,
        } };
        try self.rendererQueue.push(leg1Cmd);

        // ========================
        // Leg 2 (line)
        // ========================

        const l2p1 = rotate(self.leg2.xv1, self.leg2.yv1, cosA, sinA);
        const l2p2 = rotate(self.leg2.xv2, self.leg2.yv2, cosA, sinA);

        const leg2 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = worldX + l2p1.x,
            .yv1 = worldY + l2p1.y,
            .xv2 = worldX + l2p2.x,
            .yv2 = worldY + l2p2.y,
            .color = self.color.toRl(),
            .rotationV = rotationV,
        };

        const leg2Cmd = RendererCommand{ .zOrder = 0, .data = RendererData{
            .line = leg2,
        } };
        try self.rendererQueue.push(leg2Cmd);

        // Thrust anim values
        if (self.shipEngine.thrustAnimationValue > self.shipEngine.minThrustAnimValue) {
            const t1p1 = rotate(self.thurstLine1.xv1, self.thurstLine1.yv1, cosA, sinA);
            const t1p2 = rotate(self.thurstLine1.xv2, self.thurstLine1.yv2 + self.shipEngine.thrustAnimationValue * 10, cosA, sinA);

            const intensity: f32 = MathHelper.lerp(0, 255, self.shipEngine.thrustAnimationValue * 0.1);
            const color: u8 = @intFromFloat(std.math.clamp(intensity, 0.0, 255.0));
            self.thurstColor.a = color;

            const t1 = RendererLine{
                .type = renderer.renderer.LineType.VECTOR,
                .xv1 = worldX + t1p1.x,
                .yv1 = worldY + t1p1.y,
                .xv2 = worldX + t1p2.x,
                .yv2 = worldY + t1p2.y,
                .color = self.thurstColor.toRl(),
                .rotationV = rotationV,
            };

            const t1Cmd = RendererCommand{ .zOrder = 0, .data = RendererData{
                .line = t1,
            } };
            try self.rendererQueue.push(t1Cmd);

            const t2p1 = rotate(self.thurstLine2.xv1, self.thurstLine2.yv1, cosA, sinA);
            const t2p2 = rotate(self.thurstLine2.xv2, self.thurstLine2.yv2 + self.shipEngine.thrustAnimationValue * 10, cosA, sinA);

            const t2 = RendererLine{
                .type = renderer.renderer.LineType.VECTOR,
                .xv1 = worldX + t2p1.x,
                .yv1 = worldY + t2p1.y,
                .xv2 = worldX + t2p2.x,
                .yv2 = worldY + t2p2.y,
                .color = self.thurstColor.toRl(),
                .rotationV = rotationV,
            };

            const t2Cmd = RendererCommand{ .zOrder = 0, .data = RendererData{
                .line = t2,
            } };
            try self.rendererQueue.push(t2Cmd);
        }

        // ORIGIN
        // const orgColor = Color{
        //     .a = 255,
        //     .b = 0,
        //     .g = 255,
        //     .r = 0,
        // };
        // const origin = RendererCircle{
        //     .type = renderer.renderer.CircleType.VECTOR,
        //     .xv = worldX,
        //     .yv = worldY,
        //     .rotationV = 0,
        //     .color = orgColor.toRl(),
        //     .rv = 5,
        // };
        // const originCmd = RendererCommand{ .zOrder = 0, .data = RendererData{
        //     .circle = origin,
        // } };
        // try self.rendererQueue.push(originCmd);

        // Collider points
        // try self.colliderObject.render();
    }

    pub fn handleKeyboard(self: *Ship, dt: f32) !void {
        try self.inputManager.handleKeyPress(InputHelper.getKeySpace());
        try self.inputManager.handleKeyPress(InputHelper.getKeyLeft());
        try self.inputManager.handleKeyPress(InputHelper.getKeyDown());

        if (self.debug) {
            if (self.inputManager.isKeyDown(InputHelper.getKeySpace())) {
                try self.engineCtx.?.sharedEvent.fireEvent("SHIP_THRUST");
                self.shipEngine.thrust(dt);
            }

            if (self.inputManager.isKeyDown(InputHelper.getKeyLeft())) {
                self.shipEngine.rotate(-1, dt);
            }

            if (self.inputManager.isKeyDown(InputHelper.getKeyRight())) {
                self.shipEngine.rotate(1, dt);
            }
        }
    }

    pub fn handleSounds(self: *Ship, dt: f32) !void {
        // _ = self;
        _ = dt;
        if (self.shipEngine.thrustAnimationValue > 0.05) {
            if (!self.thrustPlaying) {
                try self.engineCtx.?.audio.playMusic(self.thurstSound);
                self.thrustPlaying = true;
            }

            const timePlayed = try self.engineCtx.?.audio.getMusicTimePlayed(self.thurstSound);
            const len = try self.engineCtx.?.audio.getMusicTimeLength(self.thurstSound);
            // std.debug.print("TIME PLAYED {any}", .{len});
            if (timePlayed >= len) {
                try self.engineCtx.?.audio.seekMusic(self.thurstSound, 1.0);
            }

            try self.engineCtx.?.audio.setMusicVolume(self.thurstSound, MathHelper.lerp(0, 1, self.shipEngine.thrustAnimationValue / 2));
            try self.engineCtx.?.audio.setMusicPitch(self.thurstSound, self.shipEngine.thrustAnimationValue * 0.4);
            try self.engineCtx.?.audio.updateMusicStream(self.thurstSound);
        } else {
            if (self.thrustPlaying) {
                try self.engineCtx.?.audio.stopMusic(self.thurstSound);
                self.thrustPlaying = false;
                self.thrustLooping = false;
            }
        }
    }

    pub fn syncShipAndEngine(self: *Ship) void {
        self.transform.xv = self.shipEngine.x;
        self.transform.yv = self.shipEngine.y;
        self.transform.rotationV = self.shipEngine.currentRotationAngle;
    }

    pub fn initCollisionPoints(self: *Ship) !void {
        // const worldX = @as(f32, @floatFromInt(self.transform.x));
        // const worldY = @as(f32, @floatFromInt(self.transform.y));

        self.colliderObject = SimplePhysics.Coll_Shape_Points{
            .allocator = self.allocator,
            .rendererQueue = self.rendererQueue,
            .debug = true,
        };
        self.colliderObject.init(self.allocator);

        std.debug.print("len: {}, cap: {}\n", .{ self.colliderObject.points.items.len, self.colliderObject.points.capacity });
        std.debug.print("physics allocator: {any}\n", .{self.allocator});
        // std.debug.print("physics allocator vtable: {*}\n", .{self.allocator.vtable});

        // Body bottom point
        std.debug.print(
            "colliderObject addr={*} points_ptr={*} len={} cap={}\n",
            .{
                &self.colliderObject,
                self.colliderObject.points.items.ptr,
                self.colliderObject.points.items.len,
                self.colliderObject.points.capacity,
            },
        );
        try self.colliderObject.appendPoint(SimplePhysics.CollPoint{
            .coords = .{ .x = 0, .y = 0 },
            .localX = 0,
            .localY = -self.body.rv,
        });

        // Body left
        std.debug.print(
            "colliderObject addr={*} points_ptr={*} len={} cap={}\n",
            .{
                &self.colliderObject,
                self.colliderObject.points.items.ptr,
                self.colliderObject.points.items.len,
                self.colliderObject.points.capacity,
            },
        );
        try self.colliderObject.appendPoint(SimplePhysics.CollPoint{
            .coords = .{ .x = 0, .y = 0 },
            .localX = -self.body.rv,
            .localY = 0,
        });

        // Body right
        try self.colliderObject.appendPoint(SimplePhysics.CollPoint{
            .coords = .{ .x = 0, .y = 0 },
            .localX = self.body.rv,
            .localY = 0,
        });

        // Leg 1 bottom (relative to ship origin)
        try self.colliderObject.appendPoint(SimplePhysics.CollPoint{
            .coords = .{ .x = 0, .y = 0 },
            .localX = self.leg1.xv2,
            .localY = self.leg1.yv2,
        });

        // Leg 2 bottom (relative to ship origin)
        try self.colliderObject.appendPoint(SimplePhysics.CollPoint{
            .coords = .{ .x = 0, .y = 0 },
            .localX = self.leg2.xv2,
            .localY = self.leg2.yv2,
        });
    }

    // internals
    pub fn updateCollisionPoints(self: *Ship) void {
        const rad = std.math.degreesToRadians(self.transform.rotationV);
        const cosA = std.math.cos(rad);
        const sinA = std.math.sin(rad);

        const ox = self.transform.xv;
        const oy = self.transform.yv;

        for (self.colliderObject.points.items) |*p| {
            // Treat p.localX, p.localY as the local offset from ship origin
            const rx = p.localX * cosA - p.localY * sinA;
            const ry = p.localX * sinA + p.localY * cosA;

            p.coords.x = ox + rx;
            p.coords.y = oy + ry;
        }
    }

    pub fn initBody(self: *Ship) void {
        self.bodyRadius = self.w;

        self.body = RendererCircle{
            .type = renderer.renderer.CircleType.VECTOR,
            .xv = 0,
            .yv = 0,
            .rv = self.bodyRadius,
            .color = self.color.toRl(),
            .rotationV = 0,
        };

        self.bodyConnector = RenderRect{
            .type = renderer.renderer.RectType.VECTOR,
            .color = self.color.toRl(),
            .xv = -self.bodyRadius,
            .yv = self.bodyRadius,
            .wv = self.bodyRadius * 2,
            .hv = self.bodyRadius * 0.5,
            .rotationV = 0,
        };

        self.leg1 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = -self.bodyRadius,
            .yv1 = self.bodyRadius + self.bodyConnector.wv / 5,
            .xv2 = -self.bodyRadius - self.bodyConnector.wv / 5,
            .yv2 = self.bodyRadius + self.bodyConnector.wv * 0.5,
            .color = self.color.toRl(),
            .rotationV = 0,
        };

        self.leg2 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = self.bodyRadius,
            .yv1 = self.bodyRadius + self.bodyConnector.wv / 5,
            .xv2 = self.bodyRadius + self.bodyConnector.wv / 5,
            .yv2 = self.bodyRadius + self.bodyConnector.wv * 0.5,
            .color = self.color.toRl(),
            .rotationV = 0,
        };

        // Thrust lines 0 at start
        self.thurstLine1 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = -self.bodyRadius,
            .yv1 = self.bodyRadius,
            .xv2 = 0,
            .yv2 = self.bodyRadius,
            .color = self.color.toRl(),
            .rotationV = 0,
        };
        self.thurstLine2 = RendererLine{
            .type = renderer.renderer.LineType.VECTOR,
            .xv1 = self.bodyRadius,
            .yv1 = self.bodyRadius,
            .xv2 = 0,
            .yv2 = self.bodyRadius,
            .color = self.color.toRl(),
            .rotationV = 0,
        };
    }
};
